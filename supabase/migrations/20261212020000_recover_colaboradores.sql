-- Nomes dos colaboradores (para registrar quem reservou cada horário). Só a equipe enxerga e edita.
create table if not exists public.recover_colaboradores (
  id uuid primary key default gen_random_uuid(),
  nome text not null check (char_length(btrim(nome)) between 2 and 60),
  criado_em timestamptz not null default now()
);
create unique index if not exists recover_colaboradores_nome_uq on public.recover_colaboradores (lower(btrim(nome)));
alter table public.recover_colaboradores enable row level security;
drop policy if exists equipe_tudo on public.recover_colaboradores;
create policy equipe_tudo on public.recover_colaboradores for all to authenticated
  using (public.recover_is_equipe()) with check (public.recover_is_equipe());
revoke all on public.recover_colaboradores from anon;
grant select, insert, update, delete on public.recover_colaboradores to authenticated;

-- Quem (colaborador) fez a reserva pelo painel.
alter table public.recover_horarios add column if not exists colaborador text check (colaborador is null or char_length(colaborador) <= 60);
alter table public.recover_horarios drop constraint if exists recover_equipe_tem_colaborador;
alter table public.recover_horarios add constraint recover_equipe_tem_colaborador
  check (reservado_por is distinct from 'equipe' or colaborador is not null);
