-- =====================================================================
-- BASELINE do schema public do projeto ToRun (Supabase ukvzjjvljnlgsckdawzn)
-- Reconstruido por consultas de leitura (information_schema / pg_catalog)
-- em 2026-12-11, ANTES das fases 1 e 2 de endurecimento (20261211*.sql).
-- Sem dados e sem segredos. Tabelas bkp_* excluidas de proposito.
-- Em producao este arquivo NAO deve ser reaplicado (o estado ja existe);
-- serve para criar bancos novos (branch / local) e como ponto de partida
-- do historico de migracoes.
-- Ordem: extensoes, tabelas, constraints, indices, funcoes, triggers,
-- RLS + politicas, grants, storage.
-- =====================================================================

create extension if not exists pgcrypto;
create extension if not exists "uuid-ossp";

-- ---------------------------------------------------------------------
-- 1. Tabelas
-- ---------------------------------------------------------------------
create table if not exists public.perfis (
  id uuid not null,
  nome text default ''::text not null,
  email text,
  papel text default 'aluno'::text not null,
  plano text default ''::text,
  ativo boolean default false not null,
  criado_em timestamp with time zone default now() not null,
  nascimento date,
  peso_kg numeric,
  altura_cm numeric,
  proximo_venc date,
  liberado boolean default false not null,
  tipo text default 'consultoria'::text not null,
  exp_inicio date,
  exp_fim date
);

create table if not exists public.avaliacoes (
  id uuid default gen_random_uuid() not null,
  aluno_id uuid not null,
  criado_em timestamp with time zone default now() not null,
  video_path text,
  tipo text default 'lateral'::text not null,
  obs_atleta text,
  status text default 'enviado'::text not null,
  frame_path text,
  pontos jsonb,
  itens jsonb,
  pontuacao numeric,
  nota numeric,
  mensagem text,
  blocos_rec jsonb,
  analisada_em timestamp with time zone,
  quadros jsonb,
  video2_path text,
  ritmo_seg integer,
  temporais jsonb,
  visual jsonb,
  video3_path text,
  modelo text default 'completa'::text not null,
  origem text default 'compra'::text not null,
  pag_status text default 'pendente'::text not null,
  comprovante_path text,
  valor numeric,
  ref_id uuid,
  audio_path text
);

create table if not exists public.biblioteca (
  id bigint generated always as identity not null,
  categoria text not null,
  nome text not null,
  texto text,
  itens jsonb default '[]'::jsonb not null,
  ordem integer default 0 not null,
  criado_em timestamp with time zone default now() not null
);

create table if not exists public.recordes (
  id bigint generated always as identity not null,
  aluno_id uuid not null,
  prova text not null,
  distancia_km numeric not null,
  tempo_seg integer not null,
  data date not null,
  local text default ''::text,
  criado_em timestamp with time zone default now() not null,
  teste boolean default false not null
);

create table if not exists public.calendario (
  id bigint generated always as identity not null,
  aluno_id uuid not null,
  nome text not null,
  data date not null,
  distancia_km numeric,
  local text,
  prioridade text default 'B'::text not null,
  meta_seg integer,
  meta_txt text,
  obs text,
  resultado_seg integer,
  recorde_id bigint,
  criado_em timestamp with time zone default now() not null,
  colocacao text,
  resultado_obs text
);

create table if not exists public.config_avaliacao (
  id integer default 1 not null,
  preco_simples numeric default 0 not null,
  preco_completa numeric default 0 not null,
  desconto_pct numeric default 0 not null,
  reav_semanas integer default 6 not null,
  gold_meses integer default 2 not null,
  pix_chave text,
  pix_nome text,
  atualizado_em timestamp with time zone default now()
);

create table if not exists public.config_experiencia (
  id integer default 1 not null,
  vagas integer default 3 not null,
  semanas integer default 6 not null
);

create table if not exists public.materiais (
  id bigint generated always as identity not null,
  titulo text not null,
  descricao text default ''::text,
  url text not null,
  ordem integer default 0,
  criado_em timestamp with time zone default now() not null
);

create table if not exists public.pagamentos (
  id bigint generated always as identity not null,
  aluno_id uuid not null,
  referencia date,
  arquivo text,
  status text default 'enviado'::text not null,
  obs text,
  criado_em timestamp with time zone default now() not null
);

create table if not exists public.planos (
  id bigint generated always as identity not null,
  nome text not null,
  descricao text,
  semanas smallint default 4 not null,
  criado_em timestamp with time zone default now() not null,
  categoria text default 'Variados'::text not null
);

create table if not exists public.plano_treinos (
  id bigint generated always as identity not null,
  plano_id bigint not null,
  semana smallint not null,
  dia smallint not null,
  tipo text,
  titulo text,
  descricao text,
  distancia_km numeric,
  duracao_min integer,
  blocos jsonb default '[]'::jsonb not null,
  criado_em timestamp with time zone default now() not null
);

create table if not exists public.treinos (
  id bigint generated always as identity not null,
  aluno_id uuid not null,
  data date not null,
  tipo text default 'Rodagem'::text not null,
  titulo text default ''::text not null,
  descricao text default ''::text not null,
  distancia_km numeric,
  duracao_min integer,
  criado_em timestamp with time zone default now() not null,
  series integer,
  repeticoes integer,
  dist_m integer,
  dur_seg integer,
  pausa_seg integer,
  ritmo_seg integer,
  intensidade_pct integer,
  marca_ref text,
  fk_modo text,
  fk_a integer,
  fk_b integer,
  aquecimento text,
  aquec_min integer,
  forca jsonb default '[]'::jsonb not null,
  blocos jsonb default '[]'::jsonb not null,
  ciclo_dist text,
  ciclo_fase text
);

create table if not exists public.registros (
  id bigint generated always as identity not null,
  treino_id bigint,
  aluno_id uuid not null,
  data date not null,
  feito boolean default true not null,
  distancia_km numeric,
  duracao_min integer,
  pse smallint,
  sensacao text,
  comentario text,
  criado_em timestamp with time zone default now() not null,
  cumpriu text,
  sono_h numeric,
  sono_q smallint,
  energia smallint,
  dor smallint,
  dor_local text,
  estresse smallint,
  alimentacao smallint,
  fc_rep smallint,
  agua_l numeric,
  recorde_id bigint
);

create table if not exists public.relatorios (
  id bigint generated always as identity not null,
  aluno_id uuid not null,
  inicio date not null,
  fim date not null,
  dados jsonb default '{}'::jsonb not null,
  mensagem text,
  criado_em timestamp with time zone default now() not null
);

-- ---------------------------------------------------------------------
-- 2. Constraints (PK, UNIQUE, CHECK, FK)
-- ---------------------------------------------------------------------
alter table public.avaliacoes add constraint avaliacoes_pkey PRIMARY KEY (id);
alter table public.biblioteca add constraint biblioteca_pkey PRIMARY KEY (id);
alter table public.calendario add constraint calendario_pkey PRIMARY KEY (id);
alter table public.config_avaliacao add constraint config_avaliacao_pkey PRIMARY KEY (id);
alter table public.config_experiencia add constraint config_experiencia_pkey PRIMARY KEY (id);
alter table public.materiais add constraint materiais_pkey PRIMARY KEY (id);
alter table public.pagamentos add constraint pagamentos_pkey PRIMARY KEY (id);
alter table public.perfis add constraint perfis_pkey PRIMARY KEY (id);
alter table public.plano_treinos add constraint plano_treinos_pkey PRIMARY KEY (id);
alter table public.planos add constraint planos_pkey PRIMARY KEY (id);
alter table public.recordes add constraint recordes_pkey PRIMARY KEY (id);
alter table public.registros add constraint registros_pkey PRIMARY KEY (id);
alter table public.relatorios add constraint relatorios_pkey PRIMARY KEY (id);
alter table public.treinos add constraint treinos_pkey PRIMARY KEY (id);

alter table public.calendario add constraint calendario_prioridade_check CHECK ((prioridade = ANY (ARRAY['A'::text, 'B'::text, 'C'::text])));
alter table public.config_avaliacao add constraint config_avaliacao_id_check CHECK ((id = 1));
alter table public.config_experiencia add constraint config_experiencia_id_check CHECK ((id = 1));
alter table public.pagamentos add constraint pagamentos_status_check CHECK ((status = ANY (ARRAY['enviado'::text, 'aprovado'::text, 'recusado'::text])));
alter table public.perfis add constraint perfis_altura_cm_check CHECK (((altura_cm >= (100)::numeric) AND (altura_cm <= (250)::numeric)));
alter table public.perfis add constraint perfis_papel_check CHECK ((papel = ANY (ARRAY['aluno'::text, 'treinador'::text])));
alter table public.perfis add constraint perfis_peso_kg_check CHECK (((peso_kg >= (20)::numeric) AND (peso_kg <= (250)::numeric)));
alter table public.plano_treinos add constraint plano_treinos_dia_check CHECK (((dia >= 0) AND (dia <= 6)));
alter table public.plano_treinos add constraint plano_treinos_semana_check CHECK ((semana >= 1));
alter table public.planos add constraint planos_semanas_check CHECK (((semanas >= 1) AND (semanas <= 52)));
alter table public.registros add constraint registros_alimentacao_check CHECK (((alimentacao >= 1) AND (alimentacao <= 5)));
alter table public.registros add constraint registros_dor_check CHECK (((dor >= 1) AND (dor <= 5)));
alter table public.registros add constraint registros_energia_check CHECK (((energia >= 1) AND (energia <= 5)));
alter table public.registros add constraint registros_estresse_check CHECK (((estresse >= 1) AND (estresse <= 5)));
alter table public.registros add constraint registros_fc_rep_check CHECK (((fc_rep >= 25) AND (fc_rep <= 140)));
alter table public.registros add constraint registros_pse_check CHECK (((pse >= 0) AND (pse <= 10)));
alter table public.registros add constraint registros_sono_q_check CHECK (((sono_q >= 1) AND (sono_q <= 5)));

alter table public.perfis add constraint perfis_id_fkey FOREIGN KEY (id) REFERENCES auth.users(id) ON DELETE CASCADE;
alter table public.avaliacoes add constraint avaliacoes_aluno_id_fkey FOREIGN KEY (aluno_id) REFERENCES perfis(id) ON DELETE CASCADE;
alter table public.avaliacoes add constraint avaliacoes_ref_id_fkey FOREIGN KEY (ref_id) REFERENCES avaliacoes(id) ON DELETE SET NULL;
alter table public.recordes add constraint recordes_aluno_id_fkey FOREIGN KEY (aluno_id) REFERENCES perfis(id) ON DELETE CASCADE;
alter table public.calendario add constraint calendario_aluno_id_fkey FOREIGN KEY (aluno_id) REFERENCES perfis(id) ON DELETE CASCADE;
alter table public.calendario add constraint calendario_recorde_id_fkey FOREIGN KEY (recorde_id) REFERENCES recordes(id) ON DELETE SET NULL;
alter table public.pagamentos add constraint pagamentos_aluno_id_fkey FOREIGN KEY (aluno_id) REFERENCES perfis(id) ON DELETE CASCADE;
alter table public.plano_treinos add constraint plano_treinos_plano_id_fkey FOREIGN KEY (plano_id) REFERENCES planos(id) ON DELETE CASCADE;
alter table public.treinos add constraint treinos_aluno_id_fkey FOREIGN KEY (aluno_id) REFERENCES perfis(id) ON DELETE CASCADE;
alter table public.registros add constraint registros_aluno_id_fkey FOREIGN KEY (aluno_id) REFERENCES perfis(id) ON DELETE CASCADE;
alter table public.registros add constraint registros_recorde_id_fkey FOREIGN KEY (recorde_id) REFERENCES recordes(id) ON DELETE SET NULL;
alter table public.registros add constraint registros_treino_id_fkey FOREIGN KEY (treino_id) REFERENCES treinos(id) ON DELETE SET NULL;
alter table public.relatorios add constraint relatorios_aluno_id_fkey FOREIGN KEY (aluno_id) REFERENCES perfis(id) ON DELETE CASCADE;

-- ---------------------------------------------------------------------
-- 3. Indices
-- ---------------------------------------------------------------------
CREATE INDEX treinos_aluno_data ON public.treinos USING btree (aluno_id, data);
CREATE UNIQUE INDEX registros_um_por_treino ON public.registros USING btree (treino_id) WHERE (treino_id IS NOT NULL);
CREATE INDEX registros_aluno_data ON public.registros USING btree (aluno_id, data);
CREATE INDEX pagamentos_aluno ON public.pagamentos USING btree (aluno_id, criado_em DESC);
CREATE INDEX avaliacoes_aluno_idx ON public.avaliacoes USING btree (aluno_id, criado_em DESC);
CREATE INDEX plano_treinos_plano ON public.plano_treinos USING btree (plano_id, semana, dia);
CREATE INDEX relatorios_aluno ON public.relatorios USING btree (aluno_id, fim DESC);
CREATE INDEX calendario_aluno ON public.calendario USING btree (aluno_id, data);

-- ---------------------------------------------------------------------
-- 4. Funcoes (helpers primeiro)
-- ---------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public._r(x numeric, step numeric)
 RETURNS integer
 LANGUAGE sql
 IMMUTABLE
AS $function$ select (round(x/step)*step)::int $function$;

CREATE OR REPLACE FUNCTION public._lbl(d numeric)
 RETURNS text
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select case when d >= 1000 then replace(trim(trailing '.' from trim(trailing '0' from to_char(d/1000.0,'FM999990.0'))),'.',',')||' km' else round(d)::text||' m' end $function$;

CREATE OR REPLACE FUNCTION public._bloco_km(b jsonb)
 RETURNS numeric
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select case
    when b->>'tipo'='Fartlek' then case when b->>'fk'='dist' then coalesce((b->>'re')::numeric,1)*(coalesce((b->>'a')::numeric,0)+coalesce((b->>'b')::numeric,0)) end
    when b->>'tipo' in ('Rodagem','Regenerativo','Longão','Tempo run') then coalesce((b->>'dist_m')::numeric, case when b ? 'tempo' and b ? 'ritmo' then (b->>'tempo')::numeric/(b->>'ritmo')::numeric*1000 end)
    when b->>'tipo' in ('Descanso','Teste') then null
    else case when b ? 'dist_m' then coalesce((b->>'se')::numeric,1)*coalesce((b->>'re')::numeric,1)*(b->>'dist_m')::numeric end end $function$;

CREATE OR REPLACE FUNCTION public._bloco_seg(b jsonb)
 RETURNS numeric
 LANGUAGE sql
 IMMUTABLE
AS $function$
  select case
    when b->>'tipo'='Fartlek' then case when b->>'fk'='tempo' then coalesce((b->>'re')::numeric,1)*(coalesce((b->>'a')::numeric,0)+coalesce((b->>'b')::numeric,0)) end
    when b->>'tipo' in ('Rodagem','Regenerativo','Longão','Tempo run') then (b->>'tempo')::numeric
    else null end $function$;

CREATE OR REPLACE FUNCTION public._adaptar_bloco(b jsonb, cat text)
 RETURNS jsonb
 LANGUAGE plpgsql
 IMMUTABLE
AS $function$
declare t text := b->>'tipo'; d numeric; re numeric; se numeric; n numeric; tot numeric; pct numeric; a numeric; bb numeric; nome text := b->>'nome';
  ft numeric := case cat when '10 km' then 1.25 when '21 km' then 1.6 else 2.0 end;
  fd numeric := case cat when '10 km' then 1.3 when '21 km' then 1.8 else 2.2 end;
begin
  if b->>'k' <> 'pr' then return b; end if;
  if b ? 'ritmo' then
    b := b - 'ritmo';
    if b ? 'obs' then b := jsonb_set(b,'{obs}',to_jsonb('No 5 km: '||(b->>'obs'))); end if;
  end if;
  if t in ('Rodagem','Tempo run') then
    if b ? 'tempo' then b := jsonb_set(b,'{tempo}',to_jsonb(greatest(300,_r((b->>'tempo')::numeric*ft,300)))); end if;
    if b ? 'dist_m' then d := greatest(1000,_r((b->>'dist_m')::numeric*fd,500)); b := jsonb_set(b,'{dist_m}',to_jsonb(d));
      if nome ~ '^[0-9,]+ km' then
        b := jsonb_set(b,'{nome}',to_jsonb(_lbl(d)||coalesce(' a '||(b->>'pct')||'%','')));
      end if;
    end if;
    return b;
  elsif t='Regenerativo' then
    if b ? 'dist_m' and cat<>'10 km' then b := jsonb_set(b,'{dist_m}',to_jsonb(_r((b->>'dist_m')::numeric*1.5,500))); end if;
    return b;
  elsif t='Longão' then
    d := (b->>'dist_m')::numeric;
    d := case cat when '10 km' then least(_r(d*1.15,1000),20000) when '21 km' then least(_r(d*1.4,1000),28000) else least(_r(d*1.8,1000),35000) end;
    return jsonb_set(b,'{dist_m}',to_jsonb(d));
  elsif t='Fartlek' then
    re := coalesce((b->>'re')::numeric,1); a := (b->>'a')::numeric; bb := (b->>'b')::numeric;
    if cat in ('10 km','21 km') then re := re+2; end if;
    if b->>'fk'='dist' then
      if cat='21 km' then a := _r(a*1.5,100); bb := _r(bb*1.5,100); elsif cat='42 km' then a := _r(a*2,100); bb := _r(bb*2,100); end if;
    elsif b->>'fk'='tempo' then
      if cat='21 km' then a := _r(a*1.5,10); bb := _r(bb*1.5,10); elsif cat='42 km' then a := _r(a*2,10); bb := _r(bb*2,10); end if;
    end if;
    b := jsonb_set(b,'{re}',to_jsonb(re));
    if a is not null then b := jsonb_set(b,'{a}',to_jsonb(a)); end if;
    if bb is not null then b := jsonb_set(b,'{b}',to_jsonb(bb)); end if;
    if b ? 'obs' and b->>'fk' in ('dist','tempo') and cat<>'10 km' then
      b := jsonb_set(b,'{obs}',to_jsonb(case when b->>'fk'='dist' then _lbl(a)||' forte e '||_lbl(bb)||' leve' else coalesce(a::int||' s forte','')||coalesce(' e '||bb::int||' s leve','')||' (no 5 km: '||(b->>'obs')||')' end));
    end if;
    return b;
  elsif t in ('Descanso','Teste','Circuito','Fortalecimento','Educativos','Outro','Prova') or not (b ? 'dist_m') then
    return b;
  end if;
  d := (b->>'dist_m')::numeric; re := coalesce((b->>'re')::numeric,1); se := coalesce((b->>'se')::numeric,1); n := re*se; pct := (b->>'pct')::numeric;
  if cat='10 km' then
    if d < 1000 then re := ceil(re*1.25); else re := re+1; end if;
  elsif cat='21 km' then
    if d < 500 then tot := n*d*1.3; d := 800; re := greatest(3,round(tot/800)); se := 1; b := b - 'se'; if pct is not null then pct := pct-5; end if;
      if t='Morro' then t := 'Tiros'; end if;
    elsif d < 1000 then re := ceil(re*1.3);
    else re := re+1; end if;
  else
    if d < 1000 then tot := n*d*1.5; d := 1000; re := greatest(3,round(tot/1000)); se := 1; b := b - 'se'; if t='Morro' then t := 'Tiros'; end if;
    elsif d < 5000 then d := least(_r(d*1.5,500),5000); end if;
    if pct is not null and pct > 100 then pct := greatest(100,pct-5); end if;
  end if;
  b := jsonb_set(jsonb_set(jsonb_set(b,'{dist_m}',to_jsonb(d)),'{re}',to_jsonb(re)),'{tipo}',to_jsonb(t));
  if pct is not null then b := jsonb_set(b,'{pct}',to_jsonb(pct));
    if b ? 'obs' and (b->>'obs') ~ '^[0-9]+%' then b := jsonb_set(b,'{obs}',to_jsonb(regexp_replace(b->>'obs','^[0-9]+%',pct::int||'%'))); end if;
  end if;
  if t in ('Tiros','Morro','Intervalado') then
    b := jsonb_set(b,'{nome}',to_jsonb(case when nome ilike '%escadinha%' then 'Escadinha · '||re::int||' x '||_lbl(d)
      when t='Morro' then nome
      else (case when d<500 then 'Tiro curto' when d<1000 then 'Tiro médio' else 'Tiro longo' end)||' · '||re::int||' x '||_lbl(d) end));
  end if;
  return b;
end; $function$;

CREATE OR REPLACE FUNCTION public.e_treinador()
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select exists(select 1 from public.perfis where id = auth.uid() and papel = 'treinador');
$function$;

CREATE OR REPLACE FUNCTION public.em_dia(uid uuid)
 RETURNS boolean
 LANGUAGE sql
 STABLE SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
  select coalesce((select case when tipo = 'experiencia'
                     then exp_fim is not null and (now() at time zone 'America/Sao_Paulo')::date <= exp_fim
                     else liberado or proximo_venc is null
                       or (now() at time zone 'America/Sao_Paulo')::date <= (proximo_venc + interval '1 month')::date end
                   from perfis where id = uid), true);
$function$;

CREATE OR REPLACE FUNCTION public.adaptar_plano(p_src bigint, p_cat text, p_nome text, p_desc text)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare v_id bigint;
begin
  if not public.e_treinador() and auth.uid() is not null then raise exception 'Apenas o treinador.'; end if;
  insert into planos(nome,semanas,descricao,categoria) select p_nome, semanas, p_desc, p_cat from planos where id=p_src returning id into v_id;
  insert into plano_treinos(plano_id,semana,dia,tipo,titulo,descricao,distancia_km,duracao_min,blocos)
  select v_id, t.semana, t.dia,
    left(coalesce(nullif(concat_ws(' + ', case when x.fo then 'Fortalecimento' end, x.tipos),''),'Outro'),60),
    concat_ws(' + ', case when x.fo then 'Fortalecimento' end, x.nomes),
    t.descricao, round(x.km/1000.0,3), round(x.seg/60.0)::int, a.bl
  from plano_treinos t
  cross join lateral (
    select jsonb_agg(public._adaptar_bloco(e.v, p_cat) order by e.o) bl from jsonb_array_elements(t.blocos) with ordinality e(v,o)) a
  cross join lateral (
    select
      bool_or(e.v->>'k'='fo') fo,
      (select string_agg(tp, ' + ' order by mo) from (select q.v->>'tipo' tp, min(q.o) mo from jsonb_array_elements(a.bl) with ordinality q(v,o) where q.v->>'k'='pr' group by 1) z) tipos,
      string_agg(case when e.v->>'k'='pr' then coalesce(e.v->>'nome',e.v->>'tipo') end, ' + ' order by e.o) nomes,
      nullif(sum(case when e.v->>'k'='pr' then public._bloco_km(e.v) end),0) km,
      nullif(sum(case when e.v->>'k'='pr' then public._bloco_seg(e.v) end),0) seg
    from jsonb_array_elements(a.bl) with ordinality e(v,o)) x
  where t.plano_id = p_src;
  return v_id;
end; $function$;

CREATE OR REPLACE FUNCTION public.enviar_comprovante(p_arquivo text)
 RETURNS date
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare v_ref date; v_novo date;
begin
  if auth.uid() is null then raise exception 'Faça login.'; end if;
  if p_arquivo is null or split_part(p_arquivo, '/', 1) <> auth.uid()::text then raise exception 'Arquivo inválido.'; end if;
  select proximo_venc into v_ref from perfis where id = auth.uid() and papel = 'aluno';
  if not found then raise exception 'Perfil não encontrado.'; end if;
  v_novo := (coalesce(v_ref, current_date) + interval '1 month')::date;
  insert into pagamentos(aluno_id, referencia, arquivo) values (auth.uid(), v_ref, p_arquivo);
  perform set_config('torun.comprovante', '1', true);
  update perfis set proximo_venc = v_novo where id = auth.uid();
  perform set_config('torun.comprovante', '', true);
  return v_novo;
end; $function$;

CREATE OR REPLACE FUNCTION public.importar_plano(p_nome text, p_cat text, p_desc text, p_semanas integer, p_rows jsonb)
 RETURNS bigint
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
declare v_id bigint;
  a1 text := 'Alongamento dinâmico (1x20 m de cada):\n- Passos pequenos alongando a posterior, alternado\n- Chutar a perna para o alto\n- \"Avião\" encostando as mãos no chão\n- \"Sentar\" no ar com a perna cruzada\n- Abraçar as pernas, alternado\n- Abraçar as pernas e tentar encostar a testa no joelho, alternado';
  a2 text := 'Alongamento dinâmico (2x20 m de cada):\n- Chutar a perna para o alto\n- \"Avião\" encostando as mãos no chão\n- \"Sentar\" no ar com a perna cruzada\n- Abraçar as pernas, alternado';
begin
  if not public.e_treinador() and auth.uid() is not null then raise exception 'Apenas o treinador.'; end if;
  insert into planos(nome, semanas, descricao, categoria) values (p_nome, p_semanas, p_desc, p_cat) returning id into v_id;
  insert into plano_treinos(plano_id, semana, dia, tipo, titulo, descricao, distancia_km, duracao_min, blocos)
  select v_id, (r->>'s')::int, (r->>'d')::int, r->>'tp', r->>'ti', coalesce(r->>'ob',''), (r->>'km')::numeric, (r->>'mi')::int,
         replace(replace((r->'b')::text, '@A1@', a1), '@A2@', a2)::jsonb
  from jsonb_array_elements(p_rows) r;
  return v_id;
end; $function$;

CREATE OR REPLACE FUNCTION public.iniciar_experiencia(p_uid uuid)
 RETURNS date
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare c public.config_experiencia; n int; hoje date := (now() at time zone 'America/Sao_Paulo')::date; fim date;
begin
  if not public.e_treinador() then raise exception 'Só o treinador pode liberar experiência.'; end if;
  select * into c from public.config_experiencia where id = 1;
  select count(*) into n from public.perfis where tipo = 'experiencia' and ativo and exp_fim >= hoje and id <> p_uid;
  if n >= c.vagas then raise exception 'As % vagas de experiência estão ocupadas. Encerre ou converta uma antes.', c.vagas; end if;
  fim := hoje + c.semanas * 7;
  update public.perfis set tipo = 'experiencia', ativo = true, exp_inicio = hoje, exp_fim = fim where id = p_uid and papel = 'aluno';
  return fim;
end; $function$;

CREATE OR REPLACE FUNCTION public.novo_usuario()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  insert into public.perfis(id, email, nome, tipo)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'nome', split_part(new.email,'@',1)),
          case when new.raw_user_meta_data->>'tipo' in ('avaliacao','experiencia') then new.raw_user_meta_data->>'tipo' else 'consultoria' end)
  on conflict (id) do nothing;
  return new;
end; $function$;

CREATE OR REPLACE FUNCTION public.protege_ativo()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if auth.uid() is not null and not public.e_treinador()
     and coalesce(current_setting('torun.comprovante', true), '') <> '1' then
    new.ativo := old.ativo;
    new.plano := old.plano;
    new.proximo_venc := old.proximo_venc;
    new.liberado := old.liberado;
  end if;
  return new;
end; $function$;

CREATE OR REPLACE FUNCTION public.protege_papel()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if new.papel <> old.papel and auth.uid() is not null and not public.e_treinador() then
    new.papel := old.papel;
  end if;
  return new;
end; $function$;

CREATE OR REPLACE FUNCTION public.protege_tipo()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
begin
  if auth.uid() is not null and not public.e_treinador() then
    new.tipo := old.tipo; new.exp_inicio := old.exp_inicio; new.exp_fim := old.exp_fim;
  end if;
  return new;
end; $function$;

CREATE OR REPLACE FUNCTION public.regra_avaliacao()
 RETURNS trigger
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare c public.config_avaliacao; p public.perfis; ant public.avaliacoes;
begin
  if auth.uid() is null or public.e_treinador() then return new; end if;
  select * into c from public.config_avaliacao where id = 1;
  select * into p from public.perfis where id = auth.uid();
  new.aluno_id := auth.uid(); new.status := 'enviado'; new.itens := null; new.quadros := null;
  new.pontuacao := null; new.nota := null; new.mensagem := null; new.audio_path := null; new.frame_path := null;
  if new.origem = 'gold' then
    if coalesce(p.plano,'') <> 'Gold' or not p.ativo then raise exception 'Avaliação do plano Gold disponível só para alunos Gold.'; end if;
    if exists(select 1 from public.avaliacoes where aluno_id = auth.uid() and origem = 'gold'
              and criado_em > now() - make_interval(months => c.gold_meses)) then
      raise exception 'Você já usou a avaliação do plano Gold neste período.'; end if;
    new.modelo := 'completa'; new.pag_status := 'isento'; new.valor := 0; new.ref_id := null; new.comprovante_path := null;
    return new;
  end if;
  if new.comprovante_path is null or split_part(new.comprovante_path,'/',1) <> auth.uid()::text then
    raise exception 'Envie o comprovante do PIX.'; end if;
  if new.origem = 'reavaliacao' then
    select * into ant from public.avaliacoes where id = new.ref_id and aluno_id = auth.uid();
    if ant.id is null or ant.modelo <> 'completa' or ant.origem <> 'compra' or ant.status <> 'analisada' then
      raise exception 'Reavaliação disponível só depois de uma avaliação completa.'; end if;
    if ant.analisada_em > now() - make_interval(weeks => c.reav_semanas) then
      raise exception 'A reavaliação ainda não está liberada.'; end if;
    if exists(select 1 from public.avaliacoes where ref_id = ant.id and origem = 'reavaliacao') then
      raise exception 'Esta reavaliação já foi usada.'; end if;
    new.modelo := 'completa';
    new.valor := round(c.preco_completa * (100 - c.desconto_pct) / 100, 2);
  elsif new.origem = 'compra' then
    if new.modelo not in ('simples','completa') then raise exception 'Modelo inválido.'; end if;
    new.valor := case when new.modelo = 'simples' then c.preco_simples else c.preco_completa end;
    new.ref_id := null;
  else
    raise exception 'Origem inválida.';
  end if;
  new.pag_status := 'enviado';
  return new;
end; $function$;

CREATE OR REPLACE FUNCTION public.venc_inicial()
 RETURNS trigger
 LANGUAGE plpgsql
 SET search_path TO 'public'
AS $function$
begin
  if new.proximo_venc is null and coalesce(new.papel,'aluno') = 'aluno' then
    new.proximo_venc := ((coalesce(new.criado_em, now()) at time zone 'America/Sao_Paulo')::date + interval '1 month')::date;
  end if;
  return new;
end; $function$;

-- ---------------------------------------------------------------------
-- 5. Triggers
-- ---------------------------------------------------------------------
CREATE TRIGGER ao_criar_usuario AFTER INSERT ON auth.users FOR EACH ROW EXECUTE FUNCTION public.novo_usuario();
CREATE TRIGGER protege_papel BEFORE UPDATE ON public.perfis FOR EACH ROW EXECUTE FUNCTION public.protege_papel();
CREATE TRIGGER protege_ativo BEFORE UPDATE ON public.perfis FOR EACH ROW EXECUTE FUNCTION public.protege_ativo();
CREATE TRIGGER venc_inicial BEFORE INSERT ON public.perfis FOR EACH ROW EXECUTE FUNCTION public.venc_inicial();
CREATE TRIGGER avaliacoes_regra BEFORE INSERT ON public.avaliacoes FOR EACH ROW EXECUTE FUNCTION public.regra_avaliacao();
CREATE TRIGGER perfis_protege_tipo BEFORE UPDATE ON public.perfis FOR EACH ROW EXECUTE FUNCTION public.protege_tipo();

-- ---------------------------------------------------------------------
-- 6. RLS e politicas
-- ---------------------------------------------------------------------
alter table public.avaliacoes enable row level security;
alter table public.biblioteca enable row level security;
alter table public.calendario enable row level security;
alter table public.config_avaliacao enable row level security;
alter table public.config_experiencia enable row level security;
alter table public.materiais enable row level security;
alter table public.pagamentos enable row level security;
alter table public.perfis enable row level security;
alter table public.plano_treinos enable row level security;
alter table public.planos enable row level security;
alter table public.recordes enable row level security;
alter table public.registros enable row level security;
alter table public.relatorios enable row level security;
alter table public.treinos enable row level security;

create policy biblioteca_treinador on public.biblioteca as PERMISSIVE for ALL to authenticated
  using (e_treinador())
  with check (e_treinador());
create policy perfis_ler on public.perfis as PERMISSIVE for SELECT to authenticated
  using (((id = auth.uid()) OR e_treinador()));
create policy perfis_editar on public.perfis as PERMISSIVE for UPDATE to authenticated
  using (((id = auth.uid()) OR e_treinador()));
create policy treinos_treinador on public.treinos as PERMISSIVE for ALL to authenticated
  using (e_treinador())
  with check (e_treinador());
create policy registros_ler on public.registros as PERMISSIVE for SELECT to authenticated
  using (((aluno_id = auth.uid()) OR e_treinador()));
create policy registros_aluno on public.registros as PERMISSIVE for ALL to authenticated
  using (((aluno_id = auth.uid()) OR e_treinador()))
  with check (((aluno_id = auth.uid()) OR e_treinador()));
create policy recordes_todos on public.recordes as PERMISSIVE for ALL to authenticated
  using (((aluno_id = auth.uid()) OR e_treinador()))
  with check (((aluno_id = auth.uid()) OR e_treinador()));
create policy materiais_ler on public.materiais as PERMISSIVE for SELECT to authenticated
  using (true);
create policy materiais_treinador on public.materiais as PERMISSIVE for ALL to authenticated
  using (e_treinador())
  with check (e_treinador());
create policy relatorios_ler on public.relatorios as PERMISSIVE for SELECT to authenticated
  using (((aluno_id = auth.uid()) OR e_treinador()));
create policy relatorios_treinador on public.relatorios as PERMISSIVE for ALL to authenticated
  using (e_treinador())
  with check (e_treinador());
create policy pagamentos_ler on public.pagamentos as PERMISSIVE for SELECT to authenticated
  using (((aluno_id = auth.uid()) OR e_treinador()));
create policy pagamentos_treinador on public.pagamentos as PERMISSIVE for ALL to authenticated
  using (e_treinador())
  with check (e_treinador());
create policy treinos_ler on public.treinos as PERMISSIVE for SELECT to authenticated
  using ((((aluno_id = auth.uid()) AND em_dia(auth.uid())) OR e_treinador()));
create policy avaliacoes_ler on public.avaliacoes as PERMISSIVE for SELECT to authenticated
  using (((aluno_id = auth.uid()) OR e_treinador()));
create policy planos_treinador on public.planos as PERMISSIVE for ALL to authenticated
  using (e_treinador())
  with check (e_treinador());
create policy plano_treinos_treinador on public.plano_treinos as PERMISSIVE for ALL to authenticated
  using (e_treinador())
  with check (e_treinador());
create policy calendario_ler on public.calendario as PERMISSIVE for SELECT to authenticated
  using (((aluno_id = auth.uid()) OR e_treinador()));
create policy calendario_aluno_ins on public.calendario as PERMISSIVE for INSERT to authenticated
  with check (((aluno_id = auth.uid()) OR e_treinador()));
create policy calendario_aluno_upd on public.calendario as PERMISSIVE for UPDATE to authenticated
  using (((aluno_id = auth.uid()) OR e_treinador()))
  with check (((aluno_id = auth.uid()) OR e_treinador()));
create policy calendario_aluno_del on public.calendario as PERMISSIVE for DELETE to authenticated
  using (((aluno_id = auth.uid()) OR e_treinador()));
create policy avaliacoes_aluno_ins on public.avaliacoes as PERMISSIVE for INSERT to authenticated
  with check ((((aluno_id = auth.uid()) AND (status = 'enviado'::text) AND (itens IS NULL)) OR e_treinador()));
create policy avaliacoes_treinador_upd on public.avaliacoes as PERMISSIVE for UPDATE to authenticated
  using (e_treinador())
  with check (e_treinador());
create policy avaliacoes_aluno_del on public.avaliacoes as PERMISSIVE for DELETE to authenticated
  using ((((aluno_id = auth.uid()) AND (status = 'enviado'::text)) OR e_treinador()));
create policy config_av_ler on public.config_avaliacao as PERMISSIVE for SELECT to authenticated
  using (true);
create policy config_av_editar on public.config_avaliacao as PERMISSIVE for UPDATE to authenticated
  using (e_treinador())
  with check (e_treinador());
create policy avaliacoes_del_restrita on public.avaliacoes as RESTRICTIVE for DELETE to authenticated
  using ((e_treinador() OR (origem <> 'compra'::text) OR (pag_status = 'recusado'::text)));
create policy avaliacoes_del_pago on public.avaliacoes as RESTRICTIVE for DELETE to authenticated
  using ((e_treinador() OR (pag_status = ANY (ARRAY['isento'::text, 'recusado'::text, 'pendente'::text]))));
create policy config_exp_ler on public.config_experiencia as PERMISSIVE for SELECT to authenticated
  using (true);
create policy config_exp_editar on public.config_experiencia as PERMISSIVE for UPDATE to authenticated
  using (e_treinador())
  with check (e_treinador());

-- ---------------------------------------------------------------------
-- 7. Grants (estado de producao)
-- Tabelas: authenticated = arwd(+DxtM), anon/service_role = so D,x,t,(m)
-- (TRUNCATE/REFERENCES/TRIGGER/MAINTAIN para anon: heranca dos default
--  privileges do Supabase; o PostgREST nao expoe TRUNCATE. MAINTAIN e PG17
--  e fica de fora aqui para compatibilidade com PG16.)
-- config_avaliacao / config_experiencia: authenticated sem INSERT.
-- ---------------------------------------------------------------------
grant usage on schema public to anon, authenticated, service_role;

do $$
declare t text;
begin
  foreach t in array array['avaliacoes','biblioteca','calendario','materiais','pagamentos','perfis',
                           'plano_treinos','planos','recordes','registros','relatorios','treinos']
  loop
    execute format('grant select, insert, update, delete, truncate, references, trigger on public.%I to authenticated', t);
    execute format('grant truncate, references, trigger on public.%I to anon, service_role', t);
  end loop;
  foreach t in array array['config_avaliacao','config_experiencia']
  loop
    execute format('grant select, update, truncate, references, trigger on public.%I to authenticated', t);
    execute format('grant truncate, references, trigger on public.%I to anon, service_role', t);
  end loop;
end $$;

-- Sequences com acesso para authenticated (demais: so owner)
grant select, usage on sequence public.treinos_id_seq, public.registros_id_seq,
  public.recordes_id_seq, public.materiais_id_seq to authenticated;

-- Funcoes: EXECUTE. Em producao:
--   PUBLIC (inclui anon): e_treinador, em_dia, iniciar_experiencia, helpers _*, funcoes de trigger
--   so postgres + authenticated: adaptar_plano, enviar_comprovante, importar_plano
revoke all on function public.adaptar_plano(bigint, text, text, text) from public;
revoke all on function public.enviar_comprovante(text) from public;
revoke all on function public.importar_plano(text, text, text, integer, jsonb) from public;
grant execute on function public.adaptar_plano(bigint, text, text, text) to authenticated;
grant execute on function public.enviar_comprovante(text) to authenticated;
grant execute on function public.importar_plano(text, text, text, integer, jsonb) to authenticated;
-- (e_treinador, em_dia e iniciar_experiencia ficam com EXECUTE para PUBLIC, como em producao;
--  a fase 1 revoga de anon.)

-- ---------------------------------------------------------------------
-- 8. Storage: buckets e politicas de storage.objects
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('comprovantes', 'comprovantes', false, 10485760,
   array['image/jpeg','image/png','image/heic','image/heif','image/webp','application/pdf']),
  ('avaliacoes', 'avaliacoes', false, 52428800,
   array['video/*','image/*','audio/*','application/pdf'])
on conflict (id) do nothing;

create policy avaliacoes_del_obj on storage.objects as PERMISSIVE for DELETE to authenticated
  using (((bucket_id = 'avaliacoes'::text) AND (((storage.foldername(name))[1] = (auth.uid())::text) OR e_treinador())));
create policy avaliacoes_ler_obj on storage.objects as PERMISSIVE for SELECT to authenticated
  using (((bucket_id = 'avaliacoes'::text) AND (((storage.foldername(name))[1] = (auth.uid())::text) OR e_treinador())));
create policy avaliacoes_up on storage.objects as PERMISSIVE for INSERT to authenticated
  with check (((bucket_id = 'avaliacoes'::text) AND (((storage.foldername(name))[1] = (auth.uid())::text) OR e_treinador())));
create policy avaliacoes_upd_obj on storage.objects as PERMISSIVE for UPDATE to authenticated
  using (((bucket_id = 'avaliacoes'::text) AND e_treinador()));
create policy comprovantes_aluno_envia on storage.objects as PERMISSIVE for INSERT to authenticated
  with check (((bucket_id = 'comprovantes'::text) AND ((storage.foldername(name))[1] = (auth.uid())::text)));
create policy comprovantes_ler on storage.objects as PERMISSIVE for SELECT to authenticated
  using (((bucket_id = 'comprovantes'::text) AND (((storage.foldername(name))[1] = (auth.uid())::text) OR e_treinador())));
