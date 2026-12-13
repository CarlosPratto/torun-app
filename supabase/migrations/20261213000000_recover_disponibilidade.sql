-- Disponibilidade por colaborador: cada um bloqueia os horários em que NÃO pode atender.
-- Regra da clínica: um cliente por vez (um horário só tem uma reserva, com qualquer colaborador).

create table if not exists public.recover_indisponibilidades (
  id uuid primary key default gen_random_uuid(),
  colaborador_id uuid not null references public.recover_colaboradores(id) on delete cascade,
  inicio timestamptz not null,
  criado_em timestamptz not null default now(),
  unique (colaborador_id, inicio)
);
create index if not exists recover_indisp_inicio on public.recover_indisponibilidades (inicio);
alter table public.recover_indisponibilidades enable row level security;
drop policy if exists equipe_tudo on public.recover_indisponibilidades;
create policy equipe_tudo on public.recover_indisponibilidades for all to authenticated
  using (public.recover_is_equipe()) with check (public.recover_is_equipe());
revoke all on public.recover_indisponibilidades from anon;
grant select, insert, update, delete on public.recover_indisponibilidades to authenticated;

-- Quem vai atender (escolhido pelo cliente ou pela equipe).
alter table public.recover_horarios add column if not exists atendente_id uuid references public.recover_colaboradores(id) on delete set null;
alter table public.recover_horarios add column if not exists atendente text check (atendente is null or char_length(atendente) <= 60);

-- Lista pública de colaboradores (só nome), para o cliente escolher.
create or replace function public.recover_colaboradores_publico()
returns table (id uuid, nome text)
language sql stable security definer set search_path = public as $$
  select c.id, c.nome from public.recover_colaboradores c order by c.nome;
$$;
revoke all on function public.recover_colaboradores_publico() from public;
grant execute on function public.recover_colaboradores_publico() to anon, authenticated;

-- Horários livres; com p_colab, esconde os que esse colaborador bloqueou.
drop function if exists public.recover_horarios_livres(timestamptz, timestamptz);
create or replace function public.recover_horarios_livres(p_de timestamptz, p_ate timestamptz, p_colab uuid default null)
returns table (id uuid, inicio timestamptz, duracao_min integer)
language sql stable security definer set search_path = public as $$
  select h.id, h.inicio, h.duracao_min
  from public.recover_horarios h
  where h.status = 'livre' and h.inicio > now() and h.inicio >= p_de
    and h.inicio < least(p_ate, now() + interval '60 days')
    and (p_colab is null or not exists (
      select 1 from public.recover_indisponibilidades i where i.colaborador_id = p_colab and i.inicio = h.inicio))
  order by h.inicio limit 500;
$$;
revoke all on function public.recover_horarios_livres(timestamptz, timestamptz, uuid) from public;
grant execute on function public.recover_horarios_livres(timestamptz, timestamptz, uuid) to anon, authenticated;

-- Reserva pelo cliente, agora com colaborador opcional (null = sem preferência).
drop function if exists public.recover_reservar(uuid, text, text, text, jsonb);
create or replace function public.recover_reservar(p_id uuid, p_nome text, p_whatsapp text, p_servico text, p_triagem jsonb default null, p_colab uuid default null)
returns boolean
language plpgsql security definer set search_path = public as $$
declare n integer; w text; v_inicio timestamptz; v_nome text;
begin
  p_nome := btrim(coalesce(p_nome, ''));
  w := regexp_replace(coalesce(p_whatsapp, ''), '\D', '', 'g');
  if char_length(p_nome) not between 2 and 80 then raise exception 'nome_invalido'; end if;
  if char_length(w) not between 10 and 13 then raise exception 'whatsapp_invalido'; end if;
  if char_length(coalesce(p_servico, '')) not between 1 and 40 then raise exception 'servico_invalido'; end if;
  if p_triagem is not null and pg_column_size(p_triagem) > 4000 then p_triagem := null; end if;
  if (select count(*) from public.recover_horarios where cliente_whatsapp = w and status = 'reservado' and inicio > now()) >= 2 then
    raise exception 'limite_reservas';
  end if;
  if p_colab is not null then
    select c.nome into v_nome from public.recover_colaboradores c where c.id = p_colab;
    if v_nome is null then raise exception 'colaborador_invalido'; end if;
    select h.inicio into v_inicio from public.recover_horarios h where h.id = p_id;
    if exists (select 1 from public.recover_indisponibilidades i where i.colaborador_id = p_colab and i.inicio = v_inicio) then
      raise exception 'colaborador_indisponivel';
    end if;
  end if;
  update public.recover_horarios
     set status = 'reservado', cliente_nome = p_nome, cliente_whatsapp = w, servico = p_servico,
         triagem = p_triagem, reservado_por = 'cliente', reservado_em = now(),
         atendente_id = p_colab, atendente = v_nome
   where id = p_id and status = 'livre' and inicio > now();
  get diagnostics n = row_count;
  return n = 1;
end $$;
revoke all on function public.recover_reservar(uuid, text, text, text, jsonb, uuid) from public;
grant execute on function public.recover_reservar(uuid, text, text, text, jsonb, uuid) to anon, authenticated;
