-- Só a parte dos vídeos. Cole tudo no SQL Editor do Supabase e clique em Run.

-- ============================================================
-- Vídeos dos agendamentos: arquivos no Storage (pasta "midias"),
-- só a equipe lê e grava. Limite de 50 MB por vídeo.
-- ============================================================
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('midias', 'midias', false, 52428800, null)
on conflict (id) do update set public = false, file_size_limit = excluded.file_size_limit, allowed_mime_types = null;

drop policy if exists "midias da equipe" on storage.objects;
create policy "midias da equipe" on storage.objects for all to authenticated
  using (bucket_id = 'midias' and public.eh_equipe())
  with check (bucket_id = 'midias' and public.eh_equipe());
