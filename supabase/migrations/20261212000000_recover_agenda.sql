-- UP Recovery: agenda de horários.
-- Cliente (anônimo): só enxerga horários LIVRES (sem dados de ninguém) e só RESERVA. Nunca desmarca.
-- Equipe (usuários em recover_equipe): vê tudo, cria, reserva, desmarca e exclui.

create table if not exists public.recover_equipe (
  user_id uuid primary key references auth.users(id) on delete cascade,
  nome text,
  criado_em timestamptz not null default now()
);
alter table public.recover_equipe enable row level security;
revoke all on public.recover_equipe from anon;

create or replace function public.recover_is_equipe() returns boolean
language sql stable security definer set search_path = public as $$
  select exists (select 1 from public.recover_equipe where user_id = auth.uid());
$$;
revoke all on function public.recover_is_equipe() from public;
grant execute on function public.recover_is_equipe() to authenticated;

drop policy if exists equipe_le_propria on public.recover_equipe;
create policy equipe_le_propria on public.recover_equipe for select to authenticated using (user_id = auth.uid());

create table if not exists public.recover_horarios (
  id uuid primary key default gen_random_uuid(),
  inicio timestamptz not null,
  duracao_min integer not null check (duracao_min between 10 and 240),
  status text not null default 'livre' check (status in ('livre','reservado')),
  cliente_nome text,
  cliente_whatsapp text,
  servico text,
  triagem jsonb,
  reservado_por text check (reservado_por in ('cliente','equipe')),
  reservado_em timestamptz,
  obs text,
  criado_em timestamptz not null default now(),
  constraint recover_reservado_tem_cliente check (status = 'livre' or (cliente_nome is not null and cliente_whatsapp is not null))
);
create index if not exists recover_horarios_inicio on public.recover_horarios (inicio);
create index if not exists recover_horarios_whats on public.recover_horarios (cliente_whatsapp) where status = 'reservado';

alter table public.recover_horarios enable row level security;
revoke all on public.recover_horarios from anon;
drop policy if exists equipe_tudo on public.recover_horarios;
create policy equipe_tudo on public.recover_horarios for all to authenticated
  using (public.recover_is_equipe()) with check (public.recover_is_equipe());

-- Lista pública: só horários livres futuros, sem nenhum dado pessoal.
create or replace function public.recover_horarios_livres(p_de timestamptz, p_ate timestamptz)
returns table (id uuid, inicio timestamptz, duracao_min integer)
language sql stable security definer set search_path = public as $$
  select h.id, h.inicio, h.duracao_min
  from public.recover_horarios h
  where h.status = 'livre' and h.inicio > now() and h.inicio >= p_de
    and h.inicio < least(p_ate, now() + interval '60 days')
  order by h.inicio limit 500;
$$;

-- Reserva pelo cliente: só funciona se o horário ainda estiver livre.
create or replace function public.recover_reservar(p_id uuid, p_nome text, p_whatsapp text, p_servico text, p_triagem jsonb default null)
returns boolean
language plpgsql security definer set search_path = public as $$
declare n integer; w text;
begin
  p_nome := btrim(coalesce(p_nome, ''));
  w := regexp_replace(coalesce(p_whatsapp, ''), '\D', '', 'g');
  if char_length(p_nome) not between 2 and 80 then raise exception 'nome_invalido'; end if;
  if char_length(w) not between 10 and 13 then raise exception 'whatsapp_invalido'; end if;
  if char_length(coalesce(p_servico, '')) not between 1 and 40 then raise exception 'servico_invalido'; end if;
  if p_triagem is not null and pg_column_size(p_triagem) > 4000 then p_triagem := null; end if;
  -- limite anti-abuso: no máximo 2 sessões futuras reservadas por WhatsApp
  if (select count(*) from public.recover_horarios where cliente_whatsapp = w and status = 'reservado' and inicio > now()) >= 2 then
    raise exception 'limite_reservas';
  end if;
  update public.recover_horarios
     set status = 'reservado', cliente_nome = p_nome, cliente_whatsapp = w, servico = p_servico,
         triagem = p_triagem, reservado_por = 'cliente', reservado_em = now()
   where id = p_id and status = 'livre' and inicio > now();
  get diagnostics n = row_count;
  return n = 1;
end $$;

revoke all on function public.recover_horarios_livres(timestamptz, timestamptz) from public;
revoke all on function public.recover_reservar(uuid, text, text, text, jsonb) from public;
grant execute on function public.recover_horarios_livres(timestamptz, timestamptz) to anon, authenticated;
grant execute on function public.recover_reservar(uuid, text, text, text, jsonb) to anon, authenticated;

-- Para cadastrar alguém da equipe (depois de criar o usuário em Authentication → Users):
--   insert into public.recover_equipe (user_id, nome) select id, 'Nome' from auth.users where email = 'email@exemplo.com';
