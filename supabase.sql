-- ATENCAO: a fonte de verdade do banco agora e supabase/migrations/ (baseline + fases). Este arquivo e historico.
-- =========================================================
-- To Run RP10s – banco de dados do app
-- Cole tudo no Supabase: SQL Editor → New query → Run
-- =========================================================

-- Perfis (um por usuário do login)
create table if not exists public.perfis (
  id uuid primary key references auth.users(id) on delete cascade,
  nome text not null default '',
  email text,
  papel text not null default 'aluno' check (papel in ('aluno','treinador')),
  plano text default '',
  ativo boolean not null default false,
  criado_em timestamptz not null default now()
);

-- Treinos publicados pelo treinador
create table if not exists public.treinos (
  id bigint generated always as identity primary key,
  aluno_id uuid not null references public.perfis(id) on delete cascade,
  data date not null,
  tipo text not null default 'Rodagem',
  titulo text not null default '',
  descricao text not null default '',
  distancia_km numeric,
  duracao_min integer,
  criado_em timestamptz not null default now()
);
create index if not exists treinos_aluno_data on public.treinos(aluno_id, data);

-- Registro do treino feito (pelo aluno)
create table if not exists public.registros (
  id bigint generated always as identity primary key,
  treino_id bigint references public.treinos(id) on delete set null,
  aluno_id uuid not null references public.perfis(id) on delete cascade,
  data date not null,
  feito boolean not null default true,
  distancia_km numeric,
  duracao_min integer,
  pse smallint check (pse between 0 and 10),
  sensacao text,
  comentario text,
  criado_em timestamptz not null default now()
);
create unique index if not exists registros_um_por_treino on public.registros(treino_id) where treino_id is not null;
create index if not exists registros_aluno_data on public.registros(aluno_id, data);

-- Recordes e provas
create table if not exists public.recordes (
  id bigint generated always as identity primary key,
  aluno_id uuid not null references public.perfis(id) on delete cascade,
  prova text not null,
  distancia_km numeric not null,
  tempo_seg integer not null,
  data date not null,
  local text default '',
  criado_em timestamptz not null default now()
);

-- Materiais (e-books, checklists, links)
create table if not exists public.materiais (
  id bigint generated always as identity primary key,
  titulo text not null,
  descricao text default '',
  url text not null,
  ordem integer default 0,
  criado_em timestamptz not null default now()
);

-- Quem é treinador?
create or replace function public.e_treinador() returns boolean
language sql stable security definer set search_path = public as $$
  select exists(select 1 from public.perfis where id = auth.uid() and papel = 'treinador');
$$;

-- Cria o perfil automaticamente quando um usuário é cadastrado
create or replace function public.novo_usuario() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.perfis(id, email, nome)
  values (new.id, new.email, coalesce(new.raw_user_meta_data->>'nome', split_part(new.email,'@',1)))
  on conflict (id) do nothing;
  return new;
end; $$;
drop trigger if exists ao_criar_usuario on auth.users;
create trigger ao_criar_usuario after insert on auth.users
  for each row execute function public.novo_usuario();

-- Impede o aluno de se promover a treinador
create or replace function public.protege_papel() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.papel <> old.papel and auth.uid() is not null and not public.e_treinador() then
    new.papel := old.papel;
  end if;
  return new;
end; $$;
drop trigger if exists protege_papel on public.perfis;
create trigger protege_papel before update on public.perfis
  for each row execute function public.protege_papel();

-- ===================== Regras de acesso =====================
alter table public.perfis    enable row level security;
alter table public.treinos   enable row level security;
alter table public.registros enable row level security;
alter table public.recordes  enable row level security;
alter table public.materiais enable row level security;

drop policy if exists perfis_ler on public.perfis;
create policy perfis_ler on public.perfis for select to authenticated
  using (id = auth.uid() or public.e_treinador());
drop policy if exists perfis_editar on public.perfis;
create policy perfis_editar on public.perfis for update to authenticated
  using (id = auth.uid() or public.e_treinador());

-- Impede o aluno de se liberar sozinho
create or replace function public.protege_ativo() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if new.ativo <> old.ativo and auth.uid() is not null and not public.e_treinador() then
    new.ativo := old.ativo;
  end if;
  return new;
end; $$;
drop trigger if exists protege_ativo on public.perfis;
create trigger protege_ativo before update on public.perfis
  for each row execute function public.protege_ativo();

drop policy if exists treinos_ler on public.treinos;
create policy treinos_ler on public.treinos for select to authenticated
  using (aluno_id = auth.uid() or public.e_treinador());
drop policy if exists treinos_treinador on public.treinos;
create policy treinos_treinador on public.treinos for all to authenticated
  using (public.e_treinador()) with check (public.e_treinador());

drop policy if exists registros_ler on public.registros;
create policy registros_ler on public.registros for select to authenticated
  using (aluno_id = auth.uid() or public.e_treinador());
drop policy if exists registros_aluno on public.registros;
create policy registros_aluno on public.registros for all to authenticated
  using (aluno_id = auth.uid() or public.e_treinador())
  with check (aluno_id = auth.uid() or public.e_treinador());

drop policy if exists recordes_todos on public.recordes;
create policy recordes_todos on public.recordes for all to authenticated
  using (aluno_id = auth.uid() or public.e_treinador())
  with check (aluno_id = auth.uid() or public.e_treinador());

drop policy if exists materiais_ler on public.materiais;
create policy materiais_ler on public.materiais for select to authenticated using (true);
drop policy if exists materiais_treinador on public.materiais;
create policy materiais_treinador on public.materiais for all to authenticated
  using (public.e_treinador()) with check (public.e_treinador());

-- =========================================================
-- DEPOIS de criar a SUA conta pelo próprio app (botão "Criar conta"),
-- rode a linha abaixo trocando o e-mail para virar treinador:
-- update public.perfis set papel = 'treinador', ativo = true, nome = 'Carlos Henrique' where email = 'SEU-EMAIL@exemplo.com';
-- =========================================================

-- Permissões (necessárias em projetos novos do Supabase)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant usage, select on all sequences in schema public to authenticated;
grant execute on function public.e_treinador() to authenticated;

-- Séries, repetições, distância (m) e duração (s) de cada repetição
alter table public.treinos add column if not exists series integer;
alter table public.treinos add column if not exists repeticoes integer;
alter table public.treinos add column if not exists dist_m integer;
alter table public.treinos add column if not exists dur_seg integer;
alter table public.treinos add column if not exists pausa_seg integer;
alter table public.treinos add column if not exists ritmo_seg integer;
alter table public.treinos add column if not exists intensidade_pct integer;
alter table public.treinos add column if not exists marca_ref text;
alter table public.treinos add column if not exists fk_modo text;
alter table public.treinos add column if not exists fk_a integer;
alter table public.treinos add column if not exists fk_b integer;
alter table public.treinos add column if not exists aquecimento text;
alter table public.treinos add column if not exists aquec_min integer;
alter table public.treinos add column if not exists forca jsonb not null default '[]'::jsonb;
alter table public.treinos add column if not exists blocos jsonb not null default '[]'::jsonb;
alter table public.registros
  add column if not exists cumpriu text,
  add column if not exists sono_h numeric,
  add column if not exists sono_q smallint check (sono_q between 1 and 5),
  add column if not exists energia smallint check (energia between 1 and 5),
  add column if not exists dor smallint check (dor between 1 and 5),
  add column if not exists dor_local text,
  add column if not exists estresse smallint check (estresse between 1 and 5),
  add column if not exists alimentacao smallint check (alimentacao between 1 and 5),
  add column if not exists fc_rep smallint check (fc_rep between 25 and 140),
  add column if not exists agua_l numeric;

-- Relatórios de 4 semanas
create table if not exists public.relatorios (
  id bigint generated always as identity primary key,
  aluno_id uuid not null references public.perfis(id) on delete cascade,
  inicio date not null,
  fim date not null,
  dados jsonb not null default '{}'::jsonb,
  mensagem text,
  criado_em timestamptz not null default now()
);
create index if not exists relatorios_aluno on public.relatorios(aluno_id, fim desc);
alter table public.relatorios enable row level security;
drop policy if exists relatorios_ler on public.relatorios;
create policy relatorios_ler on public.relatorios for select to authenticated
  using (aluno_id = auth.uid() or public.e_treinador());
drop policy if exists relatorios_treinador on public.relatorios;
create policy relatorios_treinador on public.relatorios for all to authenticated
  using (public.e_treinador()) with check (public.e_treinador());
grant select, insert, update, delete on public.relatorios to authenticated;

-- Cadastro do atleta e mensalidade
alter table public.perfis
  add column if not exists nascimento date,
  add column if not exists peso_kg numeric check (peso_kg between 20 and 250),
  add column if not exists altura_cm numeric check (altura_cm between 100 and 250),
  add column if not exists proximo_venc date;
create or replace function public.venc_inicial() returns trigger
language plpgsql set search_path = public as $$
begin
  if new.proximo_venc is null and coalesce(new.papel,'aluno') = 'aluno' then
    new.proximo_venc := ((coalesce(new.criado_em, now()) at time zone 'America/Sao_Paulo')::date + interval '1 month')::date;
  end if;
  return new;
end; $$;
drop trigger if exists venc_inicial on public.perfis;
create trigger venc_inicial before insert on public.perfis
  for each row execute function public.venc_inicial();
create or replace function public.protege_ativo() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and not public.e_treinador() then
    new.ativo := old.ativo;
    new.plano := old.plano;
    new.proximo_venc := old.proximo_venc;
  end if;
  return new;
end; $$;

-- Pagamentos, comprovantes e bloqueio por atraso (2 mensalidades)
alter table public.perfis add column if not exists liberado boolean not null default false;
create table if not exists public.pagamentos (
  id bigint generated always as identity primary key,
  aluno_id uuid not null references public.perfis(id) on delete cascade,
  referencia date,
  arquivo text,
  status text not null default 'enviado' check (status in ('enviado','aprovado','recusado')),
  obs text,
  criado_em timestamptz not null default now()
);
-- (políticas, função enviar_comprovante, em_dia, bucket "comprovantes" e regra de leitura de treinos:
--  aplicadas pela migração pagamentos_comprovantes_bloqueio no Supabase)

-- Planejamentos (blocos de treino reutilizáveis)
create table if not exists public.planos (
  id bigint generated always as identity primary key,
  nome text not null, descricao text,
  semanas smallint not null default 4 check (semanas between 1 and 52),
  criado_em timestamptz not null default now()
);
create table if not exists public.plano_treinos (
  id bigint generated always as identity primary key,
  plano_id bigint not null references public.planos(id) on delete cascade,
  semana smallint not null check (semana >= 1),
  dia smallint not null check (dia between 0 and 6),
  tipo text, titulo text, descricao text, distancia_km numeric, duracao_min integer,
  blocos jsonb not null default '[]'::jsonb,
  criado_em timestamptz not null default now()
);
alter table public.planos enable row level security;
alter table public.plano_treinos enable row level security;
create policy planos_treinador on public.planos for all to authenticated using (public.e_treinador()) with check (public.e_treinador());
create policy plano_treinos_treinador on public.plano_treinos for all to authenticated using (public.e_treinador()) with check (public.e_treinador());
grant select, insert, update, delete on public.planos, public.plano_treinos to authenticated;
alter table public.recordes add column if not exists teste boolean not null default false;
alter table public.registros add column if not exists recorde_id bigint references public.recordes(id) on delete set null;

-- Calendário anual de provas
create table if not exists public.calendario (
  id bigint generated always as identity primary key,
  aluno_id uuid not null references public.perfis(id) on delete cascade,
  nome text not null, data date not null, distancia_km numeric, local text,
  prioridade text not null default 'B' check (prioridade in ('A','B','C')),
  meta_seg integer, meta_txt text, obs text, resultado_seg integer,
  recorde_id bigint references public.recordes(id) on delete set null,
  criado_em timestamptz not null default now()
);
alter table public.calendario enable row level security;
create policy calendario_ler on public.calendario for select to authenticated using (aluno_id = auth.uid() or public.e_treinador());
create policy calendario_aluno_ins on public.calendario for insert to authenticated with check (aluno_id = auth.uid() or public.e_treinador());
create policy calendario_aluno_upd on public.calendario for update to authenticated using (aluno_id = auth.uid() or public.e_treinador()) with check (aluno_id = auth.uid() or public.e_treinador());
create policy calendario_aluno_del on public.calendario for delete to authenticated using (aluno_id = auth.uid() or public.e_treinador());
grant select, insert, update, delete on public.calendario to authenticated;
alter table public.calendario add column if not exists colocacao text, add column if not exists resultado_obs text;
alter table public.planos add column if not exists categoria text not null default 'Variados';
alter table public.treinos add column if not exists ciclo_dist text, add column if not exists ciclo_fase text;

-- Biblioteca de blocos (aquecimentos, alongamentos, força, circuitos)
create table if not exists public.biblioteca (
  id bigint generated always as identity primary key,
  categoria text not null, nome text not null, texto text,
  itens jsonb not null default '[]'::jsonb, ordem int not null default 0,
  criado_em timestamptz not null default now()
);
alter table public.biblioteca enable row level security;
create policy biblioteca_treinador on public.biblioteca for all to authenticated using (public.e_treinador()) with check (public.e_treinador());
grant select, insert, update, delete on public.biblioteca to authenticated;

-- Avaliação da corrida (vídeo do atleta + análise do treinador)
create table if not exists public.avaliacoes (
  id uuid primary key default gen_random_uuid(),
  aluno_id uuid not null references public.perfis(id) on delete cascade,
  criado_em timestamptz not null default now(),
  video_path text, tipo text not null default 'lateral', obs_atleta text,
  status text not null default 'enviado', frame_path text, pontos jsonb, itens jsonb,
  pontuacao numeric, nota numeric, mensagem text, blocos_rec jsonb, analisada_em timestamptz
);
-- RLS: atleta envia/lê as suas; treinador tudo. Bucket privado "avaliacoes" (50 MB), pastas {uid}/...
grant select, insert, update, delete on public.avaliacoes to authenticated;
alter table public.avaliacoes add column if not exists quadros jsonb; -- 6 quadros: D/E × contato, apoio, propulsão
alter table public.avaliacoes add column if not exists video2_path text;  -- vídeo de costas (opcional)
alter table public.avaliacoes add column if not exists ritmo_seg int;
alter table public.avaliacoes add column if not exists temporais jsonb;   -- marcas de passada e resultados
alter table public.avaliacoes add column if not exists visual jsonb;      -- checklist visual
alter table public.avaliacoes add column if not exists video3_path text;  -- vídeo de frente (opcional)

-- Avaliação como produto (migração avaliacao_produto):
-- perfis.tipo ('consultoria' | 'avaliacao'); avaliacoes: modelo, origem (compra|gold|reavaliacao|treinador),
-- pag_status, comprovante_path, valor, ref_id, audio_path; tabela config_avaliacao (preços, desconto, PIX);
-- trigger regra_avaliacao valida Gold (1 a cada N meses), reavaliação (após N semanas) e compra (comprovante, valor calculado no servidor).
-- Período de experiência (migração periodo_experiencia): perfis.exp_inicio/exp_fim, tipo 'experiencia',
-- config_experiencia (vagas, semanas), função iniciar_experiencia(uid) com limite de vagas, em_dia bloqueia após exp_fim,
-- trigger protege_tipo (só treinador muda tipo e datas). Link de cadastro: ?experiencia
