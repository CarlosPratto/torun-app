-- Interessados: formulario proprio de inscricao (publico) e funil de vendas (so treinador).
-- O publico NAO le nem grava na tabela: so chama interessado_iniciar (etapa 1) e interessado_completar (etapa 2).
begin;

create table if not exists public.interessados (
  id uuid primary key default gen_random_uuid(),
  token uuid not null unique default gen_random_uuid(),
  token_em timestamptz not null default now(),
  criado_em timestamptz not null default now(),
  atualizado_em timestamptz not null default now(),
  vezes integer not null default 1,
  idioma text not null default 'pt' check (idioma in ('pt','es','en')),
  nome text not null check (char_length(nome) between 2 and 80),
  whatsapp text not null unique check (whatsapp ~ '^[0-9]{8,15}$'),
  pais text not null check (char_length(pais) between 2 and 40),
  objetivo text not null check (objetivo in ('comecar','primeira','melhorar','meia','maratona','outro')),
  origem text not null check (origem in ('instagram','amigo','colaborador','google','outro')),
  colaborador text check (colaborador is null or char_length(colaborador) <= 40),
  promo boolean not null default false,
  promo_em timestamptz,
  etapa smallint not null default 1 check (etapa in (1,2)),
  ficha jsonb,
  saude_em timestamptz,
  status text not null default 'novo' check (status in ('novo','conversa','aluno','perdido')),
  motivo text check (motivo is null or char_length(motivo) <= 200),
  plano text check (plano is null or plano in ('Silver','Gold')),
  virou_em date,
  obs text check (obs is null or char_length(obs) <= 1000),
  convite uuid unique,
  convite_em timestamptz
);
create index if not exists interessados_criado on public.interessados (criado_em desc);
alter table public.interessados enable row level security;

drop policy if exists interessados_treinador on public.interessados;
create policy interessados_treinador on public.interessados for all to authenticated
  using (public.e_treinador()) with check (public.e_treinador());

revoke all on public.interessados from anon, authenticated;
grant select, delete on public.interessados to authenticated;
grant update (status, motivo, plano, virou_em, obs, promo) on public.interessados to authenticated;

-- Etapa 1: contato. Repetir o mesmo WhatsApp atualiza o cadastro e preserva a situacao no funil.
create or replace function public.interessado_iniciar(p jsonb)
returns uuid language plpgsql security definer set search_path = public as $$
declare v_nome text; w text; v_tok uuid; v_promo boolean;
begin
  if p is null or jsonb_typeof(p) <> 'object' or pg_column_size(p) > 3000 then raise exception 'dados_invalidos'; end if;
  v_nome := btrim(regexp_replace(coalesce(p->>'nome',''), '[[:cntrl:]]', '', 'g'));
  w := regexp_replace(coalesce(p->>'whatsapp',''), '\D', '', 'g');
  v_promo := coalesce(p->>'promo','') = 'true';
  if char_length(v_nome) not between 2 and 80 then raise exception 'nome_invalido'; end if;
  if w !~ '^[0-9]{8,15}$' then raise exception 'whatsapp_invalido'; end if;
  if (select count(*) from public.interessados where token_em > now() - interval '1 hour') >= 80
     or exists (select 1 from public.interessados where whatsapp = w and vezes >= 20) then
    raise exception 'muitas_tentativas';
  end if;
  insert into public.interessados as i (idioma, nome, whatsapp, pais, objetivo, origem, colaborador, promo, promo_em)
  values (coalesce(p->>'idioma','pt'), v_nome, w, btrim(coalesce(p->>'pais','')), p->>'objetivo', p->>'origem',
          nullif(left(regexp_replace(lower(coalesce(p->>'colaborador','')), '[^a-z0-9_-]', '', 'g'), 40), ''),
          v_promo, case when v_promo then now() end)
  on conflict (whatsapp) do update set
    idioma = excluded.idioma, nome = excluded.nome, pais = excluded.pais, objetivo = excluded.objetivo,
    colaborador = coalesce(i.colaborador, excluded.colaborador),
    promo = excluded.promo, promo_em = excluded.promo_em,
    token = gen_random_uuid(), token_em = now(), atualizado_em = now(), vezes = i.vezes + 1
  returning i.token into v_tok;
  return v_tok;
exception when check_violation or not_null_violation then raise exception 'dados_invalidos';
end $$;

-- Etapa 2: ficha de treino. So com o token da etapa 1, por 2 dias, e com autorizacao de uso dos dados de saude.
create or replace function public.interessado_completar(p_token uuid, p_ficha jsonb, p_autoriza boolean)
returns boolean language plpgsql security definer set search_path = public as $$
declare n integer;
begin
  if p_autoriza is not true then raise exception 'autorizacao_obrigatoria'; end if;
  if p_ficha is null or jsonb_typeof(p_ficha) <> 'object' or pg_column_size(p_ficha) > 6000 then raise exception 'dados_invalidos'; end if;
  update public.interessados set ficha = p_ficha, saude_em = now(), etapa = 2, atualizado_em = now()
   where token = p_token and token_em > now() - interval '2 days';
  get diagnostics n = row_count;
  return n = 1;
end $$;

-- Convite para o app: o treinador gera o link de quem virou aluno (vale 30 dias).
create or replace function public.interessado_convidar(p_id uuid)
returns uuid language plpgsql security definer set search_path = public as $$
declare v uuid;
begin
  if not public.e_treinador() then raise exception 'sem_permissao'; end if;
  update public.interessados set convite = case when convite_em > now() - interval '30 days' then convite else gen_random_uuid() end, convite_em = now()
   where id = p_id and status = 'aluno' returning convite into v;
  if v is null then raise exception 'nao_e_aluno'; end if;
  return v;
end $$;

-- Quem tem o link recebe so o necessario para preencher o cadastro (sem telefone e sem dados de saude).
create or replace function public.interessado_convite(p_convite uuid)
returns jsonb language sql stable security definer set search_path = public as $$
  select jsonb_build_object('nome', nome, 'idioma', idioma, 'marcas', coalesce(ficha->'marcas','{}'::jsonb),
         'dias', coalesce(ficha->'dias','[]'::jsonb), 'nascimento', ficha->>'nascimento')
  from public.interessados where convite = p_convite and convite_em > now() - interval '30 days' and status = 'aluno';
$$;

revoke all on function public.interessado_convidar(uuid) from public, anon;
revoke all on function public.interessado_convite(uuid) from public;
grant execute on function public.interessado_convidar(uuid) to authenticated;
grant execute on function public.interessado_convite(uuid) to anon, authenticated;
revoke all on function public.interessado_iniciar(jsonb) from public;
revoke all on function public.interessado_completar(uuid, jsonb, boolean) from public;
grant execute on function public.interessado_iniciar(jsonb) to anon, authenticated;
grant execute on function public.interessado_completar(uuid, jsonb, boolean) to anon, authenticated;

commit;
