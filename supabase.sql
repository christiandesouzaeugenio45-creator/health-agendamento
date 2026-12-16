-- ============================================================
-- HEALTH AGENDAMENTOS — banco no Supabase
-- Cole tudo no Supabase: SQL Editor → New query → Run.
-- Pode rodar de novo sem problema.
-- Se usar outro e-mail para a equipe, troque-o na função abaixo
-- e em config.js (emailEquipe).
-- ============================================================

create table if not exists public.agendamentos (
  id    text primary key,
  dados jsonb not null default '{}'::jsonb
);
create table if not exists public.clientes (
  id    text primary key,
  dados jsonb not null default '{}'::jsonb
);
create table if not exists public.fotos (
  id  text primary key,
  img text not null,
  em  bigint
);
create table if not exists public.config (
  id    text primary key,
  dados jsonb not null default '{}'::jsonb
);

-- Só o usuário da equipe pode ler e gravar.
create or replace function public.eh_equipe() returns boolean
language sql stable as $$
  select coalesce(auth.jwt() ->> 'email', '') = 'equipe@health-agendamentos.app'
$$;

do $$
declare t text;
begin
  foreach t in array array['agendamentos','clientes','fotos','config'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "so a equipe" on public.%I', t);
    execute format('create policy "so a equipe" on public.%I for all to authenticated using (public.eh_equipe()) with check (public.eh_equipe())', t);
    execute format('revoke all on public.%I from anon', t);
    execute format('grant select, insert, update, delete on public.%I to authenticated', t);
  end loop;
end $$;

-- Atualização em tempo real entre os celulares da equipe.
do $$
begin
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and tablename='agendamentos') then
    alter publication supabase_realtime add table public.agendamentos;
  end if;
  if not exists (select 1 from pg_publication_tables where pubname='supabase_realtime' and tablename='clientes') then
    alter publication supabase_realtime add table public.clientes;
  end if;
end $$;

-- ============================================================
-- Senha da equipe: só o administrador troca.
-- A troca pelo app pede a senha do administrador, guardada só
-- como hash (bcrypt) numa tabela que ninguém do app consegue ler.
-- Para criar ou mudar a senha do administrador, rode no SQL Editor:
--   select public.definir_admin('SENHA DO ADMINISTRADOR');
-- Para definir a senha da equipe direto pelo SQL Editor:
--   select public.definir_senha_equipe('NOVA SENHA DA EQUIPE');
-- (não grave essas senhas em nenhum arquivo deste repositório)
-- ============================================================
create extension if not exists pgcrypto with schema extensions;

create table if not exists public.admin (
  id         int primary key default 1 check (id = 1),
  senha_hash text not null
);
alter table public.admin enable row level security;
revoke all on public.admin from anon, authenticated;

create or replace function public.definir_admin(senha text) returns void
language plpgsql security definer set search_path = public, extensions as $$
begin
  if length(coalesce(senha,'')) < 6 then raise exception 'A senha do administrador precisa ter pelo menos 6 caracteres'; end if;
  insert into public.admin(id, senha_hash) values (1, extensions.crypt(senha, extensions.gen_salt('bf')))
  on conflict (id) do update set senha_hash = excluded.senha_hash;
end $$;

create or replace function public.definir_senha_equipe(nova text) returns void
language plpgsql security definer set search_path = public, extensions, auth as $$
declare uid uuid;
begin
  if length(coalesce(nova,'')) < 6 then raise exception 'A senha precisa ter pelo menos 6 caracteres'; end if;
  select id into uid from auth.users where email = 'equipe@health-agendamentos.app';
  if uid is null then raise exception 'Usuário da equipe não encontrado em Authentication → Users'; end if;
  perform set_config('health.troca_admin', '1', true);
  update auth.users set encrypted_password = extensions.crypt(nova, extensions.gen_salt('bf')), updated_at = now() where id = uid;
  -- desconecta todos os celulares: entram de novo com a senha nova
  delete from auth.refresh_tokens where user_id = uid::text;
  delete from auth.sessions where user_id = uid;
end $$;

create or replace function public.trocar_senha_equipe(senha_admin text, nova text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare h text;
begin
  if not public.eh_equipe() then return 'nao_autorizado'; end if;
  select senha_hash into h from public.admin where id = 1;
  if h is null then return 'sem_admin'; end if;
  if extensions.crypt(coalesce(senha_admin,''), h) <> h then perform pg_sleep(1); return 'admin_incorreta'; end if;
  if length(coalesce(nova,'')) < 6 then return 'curta'; end if;
  perform public.definir_senha_equipe(nova);
  return 'ok';
end $$;

-- Confere a senha do administrador (para abrir a aba Histórico).
create or replace function public.confere_admin(senha text) returns text
language plpgsql security definer set search_path = public, extensions as $$
declare h text;
begin
  if not public.eh_equipe() then return 'nao_autorizado'; end if;
  select senha_hash into h from public.admin where id = 1;
  if h is null then return 'sem_admin'; end if;
  if extensions.crypt(coalesce(senha,''), h) <> h then perform pg_sleep(1); return 'admin_incorreta'; end if;
  return 'ok';
end $$;
revoke all on function public.confere_admin(text) from public, anon;
grant execute on function public.confere_admin(text) to authenticated;

revoke all on function public.definir_admin(text) from public, anon, authenticated;
revoke all on function public.definir_senha_equipe(text) from public, anon, authenticated;
revoke all on function public.trocar_senha_equipe(text, text) from public, anon;
grant execute on function public.trocar_senha_equipe(text, text) to authenticated;

-- Impede que a senha da equipe seja trocada por fora desta função
-- (por exemplo, alguém da equipe usando o próprio login para mudá-la).
create or replace function public.bloqueia_troca_senha_equipe() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.email = 'equipe@health-agendamentos.app'
     and new.encrypted_password is distinct from old.encrypted_password
     and coalesce(current_setting('health.troca_admin', true), '') <> '1' then
    raise exception 'Só o administrador pode trocar a senha da equipe';
  end if;
  return new;
end $$;
drop trigger if exists bloqueia_troca_senha_equipe on auth.users;
create trigger bloqueia_troca_senha_equipe before update on auth.users
  for each row execute function public.bloqueia_troca_senha_equipe();

-- ============================================================
-- Vídeos dos agendamentos: arquivos no Storage (pasta "midias"),
-- só a equipe lê e grava. Limite de 50 MB por vídeo.
-- ============================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('midias', 'midias', false, 52428800, array['video/mp4','video/webm','video/quicktime','video/3gpp','video/x-matroska'])
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "midias da equipe" on storage.objects;
create policy "midias da equipe" on storage.objects for all to authenticated
  using (bucket_id = 'midias' and public.eh_equipe())
  with check (bucket_id = 'midias' and public.eh_equipe());
