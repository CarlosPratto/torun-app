-- WhatsApp de cada colaborador (só dígitos, com DDI+DDD), para o cliente falar direto com quem vai atender.
alter table public.recover_colaboradores add column if not exists whatsapp text;
alter table public.recover_colaboradores drop constraint if exists recover_colab_whatsapp_fmt;
alter table public.recover_colaboradores add constraint recover_colab_whatsapp_fmt check (whatsapp is null or whatsapp ~ '^[0-9]{12,13}$');

drop function if exists public.recover_colaboradores_publico();
create or replace function public.recover_colaboradores_publico()
returns table (id uuid, nome text, whatsapp text)
language sql stable security definer set search_path = public as $$
  select c.id, c.nome, c.whatsapp from public.recover_colaboradores c order by c.nome;
$$;
revoke all on function public.recover_colaboradores_publico() from public;
grant execute on function public.recover_colaboradores_publico() to anon, authenticated;
