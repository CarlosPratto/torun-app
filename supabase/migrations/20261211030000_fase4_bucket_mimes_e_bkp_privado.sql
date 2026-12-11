-- FASE 4 (aplicada em producao): A9 e A6.
-- A9: lista explicita de tipos no bucket avaliacoes (sem svg); limite de 50 MB mantido.
update storage.buckets
   set allowed_mime_types = array[
     'image/jpeg','image/png','image/webp',
     'video/mp4','video/quicktime','video/webm',
     'audio/mpeg','audio/mp3','audio/mp4','audio/x-m4a','audio/aac','audio/ogg','audio/wav','audio/x-wav','audio/webm',
     'application/pdf']
 where id = 'avaliacoes';

-- A6: tira os backups do schema exposto pela API, sem apagar dados (reversivel).
create schema if not exists backup_privado;
revoke all on schema backup_privado from public, anon, authenticated;
alter table if exists public.bkp_biblioteca_20261210 set schema backup_privado;
alter table if exists public.bkp_plano_treinos_20261210 set schema backup_privado;
alter table if exists public.bkp_treinos_20261210 set schema backup_privado;
-- para restaurar: alter table backup_privado.<tabela> set schema public;
-- para apagar de vez (depois de exportar): drop schema backup_privado cascade;
