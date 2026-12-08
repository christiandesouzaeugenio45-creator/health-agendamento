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
