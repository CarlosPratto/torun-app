-- #####################################################################
-- #                                                                   #
-- #   ATENCAO: NUNCA RODE ESTE ARQUIVO EM PRODUCAO.                   #
-- #                                                                   #
-- #   Rodar somente em branch de desenvolvimento do Supabase, em um   #
-- #   Supabase local (supabase start) ou em Postgres descartavel com  #
-- #   tests/rls/00_local_stubs.sql + baseline aplicados.              #
-- #                                                                   #
-- #   O script cria usuarios de teste em auth.users e roda tudo       #
-- #   dentro de BEGIN ... ROLLBACK (nada persiste), e aborta sozinho  #
-- #   se auth.users ja tiver qualquer linha (protecao contra banco    #
-- #   com dados reais). Mesmo assim: so em banco de teste.            #
-- #                                                                   #
-- #####################################################################
--
-- Uso:
--   psql "$DATABASE_URL" -v ON_ERROR_STOP=1 -f tests/rls/rls_tests.sql
--   (adicione -v strict=1 para tambem exigir os casos PHASE12)
--
-- Fases:
--   NOW     deve passar com o schema atual (baseline). Falha = regressao.
--   PHASE12 so passa depois das fases 1 e 2 (migracoes 20261211*.sql).
--           Hoje e ESPERADO FALHAR. Com -v strict=1 vira falha de verdade.
--   OPEN    caso extra de defesa em profundidade, sem fase definida.
--
-- Atores: A e B = alunos; T = treinador.

\set ON_ERROR_STOP on
\if :{?strict}
\else
  \set strict 0
\endif

begin;

-- ---------------------------------------------------------------------
-- Protecao: banco precisa estar sem usuarios reais
-- ---------------------------------------------------------------------
do $$
begin
  if exists (select 1 from auth.users) then
    raise exception 'ABORTADO: auth.users ja tem linhas. Use um banco/branch de teste VAZIO (nunca producao).';
  end if;
end $$;

-- ---------------------------------------------------------------------
-- Mini harness (saida dos selects auxiliares silenciada ate o relatorio)
\o /dev/null
-- ---------------------------------------------------------------------
create schema _t;
create table _t.res (id serial primary key, name text, phase text, passed boolean);
create table _t.kv (k text primary key, v text);
grant usage on schema _t to public;
grant all on all tables in schema _t to public;
grant all on all sequences in schema _t to public;

create function _t.check(p_name text, p_cond boolean, p_phase text default 'NOW') returns void
language plpgsql as $$ begin insert into _t.res(name, phase, passed) values (p_name, p_phase, coalesce(p_cond, false)); end $$;

-- passa se o SQL levantar erro (incluindo permission denied / RLS / trigger)
create function _t.throws(p_name text, p_sql text, p_phase text default 'NOW') returns void
language plpgsql as $$
declare ok boolean := false;
begin
  -- se o SQL tiver sucesso (nao deveria), o subbloco e desfeito para nao poluir os proximos casos
  begin
    begin execute p_sql; raise exception 'nao levantou erro' using errcode = 'T0001';
    exception when sqlstate 'T0001' then ok := false; when others then ok := true; end;
  end;
  insert into _t.res(name, phase, passed) values (p_name, p_phase, ok);
end $$;

-- passa se o SQL NAO levantar erro
create function _t.nothrows(p_name text, p_sql text, p_phase text default 'NOW') returns void
language plpgsql as $$
declare ok boolean := true;
begin
  begin execute p_sql; exception when others then ok := false; end;
  insert into _t.res(name, phase, passed) values (p_name, p_phase, ok);
end $$;

-- executa ignorando erro
create function _t.try(p_sql text) returns void language plpgsql as $$
begin begin execute p_sql; exception when others then null; end; end $$;

-- linhas afetadas; -1 se der erro
create function _t.rowcount(p_sql text) returns int language plpgsql as $$
declare n int;
begin execute p_sql; get diagnostics n = row_count; return n;
exception when others then return -1; end $$;

-- em_dia(outro) nao pode revelar o estado de outro aluno:
-- ou erra, ou devolve o mesmo que para um uid inexistente.
create function _t.em_dia_nao_vaza(p_other uuid) returns boolean language plpgsql as $$
declare r1 boolean; r2 boolean;
begin
  r1 := public.em_dia(p_other);
  r2 := public.em_dia(gen_random_uuid());
  return r1 is null or r1 is not distinct from r2;
exception when others then return true;
end $$;

create function _t.noclaims() returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', '', true);
  perform set_config('request.jwt.claim.sub', '', true);
  perform set_config('request.jwt.claim.role', '', true);
end $$;

create function _t.claims(p_uid uuid, p_role text default 'authenticated') returns void language plpgsql as $$
begin
  perform set_config('request.jwt.claims', json_build_object('sub', p_uid, 'role', p_role)::text, true);
  perform set_config('request.jwt.claim.sub', coalesce(p_uid::text, ''), true);
  perform set_config('request.jwt.claim.role', p_role, true);
end $$;

-- ---------------------------------------------------------------------
-- Seed (como superuser: auth.uid() = null, triggers de protecao nao agem)
-- ---------------------------------------------------------------------
insert into auth.users(id, email) values
  ('aaaaaaaa-0000-0000-0000-00000000000a', 'aluno.a@teste.invalid'),
  ('bbbbbbbb-0000-0000-0000-00000000000b', 'aluno.b@teste.invalid'),
  ('cccccccc-0000-0000-0000-00000000000c', 'treinador@teste.invalid');
-- perfis foram criados pelo trigger ao_criar_usuario
update public.perfis set papel = 'treinador', ativo = true where id = 'cccccccc-0000-0000-0000-00000000000c';
update public.perfis set ativo = true, proximo_venc = current_date + 10 where id = 'aaaaaaaa-0000-0000-0000-00000000000a';  -- em dia
update public.perfis set ativo = true, proximo_venc = current_date - 90 where id = 'bbbbbbbb-0000-0000-0000-00000000000b';  -- vencido

insert into _t.kv values ('venc_a', (current_date + 10)::text);

insert into public.config_avaliacao(id, preco_simples, preco_completa, desconto_pct, reav_semanas, gold_meses)
  values (1, 50, 100, 10, 6, 2) on conflict (id) do update
  set preco_simples = 50, preco_completa = 100, desconto_pct = 10, reav_semanas = 6, gold_meses = 2;
insert into public.config_experiencia(id, vagas, semanas) values (1, 3, 6)
  on conflict (id) do update set vagas = 3, semanas = 6;

insert into storage.buckets(id, name, public) values ('comprovantes','comprovantes',false), ('avaliacoes','avaliacoes',false)
  on conflict (id) do nothing;
insert into storage.objects(bucket_id, name) values
  ('comprovantes', 'aaaaaaaa-0000-0000-0000-00000000000a/real1.pdf'),
  ('comprovantes', 'bbbbbbbb-0000-0000-0000-00000000000b/real.pdf'),
  ('comprovantes', 'aaaaaaaa-0000-0000-0000-00000000000a/so_em_comprovantes.pdf'),
  -- o app envia o comprovante da avaliacao ao bucket 'avaliacoes' antes do insert
  ('avaliacoes', 'aaaaaaaa-0000-0000-0000-00000000000a/real1.pdf');

insert into public.treinos(id, aluno_id, data, titulo) overriding system value values
  (900001, 'aaaaaaaa-0000-0000-0000-00000000000a', current_date, 'treino A'),
  (900002, 'bbbbbbbb-0000-0000-0000-00000000000b', current_date, 'treino B');
insert into public.recordes(id, aluno_id, prova, distancia_km, tempo_seg, data) overriding system value values
  (900001, 'bbbbbbbb-0000-0000-0000-00000000000b', '5 km', 5, 1500, current_date);

insert into public.avaliacoes(id, aluno_id, origem, modelo, pag_status, status, valor, comprovante_path) values
  ('b0000000-0000-0000-0000-000000000001', 'bbbbbbbb-0000-0000-0000-00000000000b', 'compra', 'completa', 'enviado', 'enviado', 100, 'bbbbbbbb-0000-0000-0000-00000000000b/real.pdf'),
  ('a0000000-0000-0000-0000-000000000001', 'aaaaaaaa-0000-0000-0000-00000000000a', 'compra', 'completa', 'enviado', 'enviado', 100, 'aaaaaaaa-0000-0000-0000-00000000000a/real1.pdf'),
  ('a0000000-0000-0000-0000-000000000002', 'aaaaaaaa-0000-0000-0000-00000000000a', 'compra', 'simples',  'recusado', 'enviado', 50, 'aaaaaaaa-0000-0000-0000-00000000000a/real1.pdf');

-- =====================================================================
-- ALUNO A
-- =====================================================================
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');

select _t.check('A le so o proprio perfil', (select count(*) from public.perfis) = 1);
select _t.check('A nao ve treinos de B', (select count(*) from public.treinos where aluno_id = 'bbbbbbbb-0000-0000-0000-00000000000b') = 0);
select _t.check('A ve o proprio treino (em dia)', (select count(*) from public.treinos where aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a') = 1);
select _t.check('A nao ve pagamentos/avaliacoes de B',
  (select count(*) from public.avaliacoes where aluno_id = 'bbbbbbbb-0000-0000-0000-00000000000b') = 0);
select _t.check('A nao altera perfil de B (0 linhas)',
  _t.rowcount($q$update public.perfis set nome = 'hack' where id = 'bbbbbbbb-0000-0000-0000-00000000000b'$q$) <= 0);

-- --- A tenta se promover / se liberar / mexer em vencimento ---------
select _t.try($q$update public.perfis set papel = 'treinador', ativo = false, tipo = 'experiencia',
  liberado = true, proximo_venc = '2099-01-01', plano = 'Gold', exp_inicio = '2099-01-01', exp_fim = '2099-01-01'
  where id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$);
reset role;
select _t.noclaims();
select _t.check('A nao muda papel',       (select papel = 'aluno'        from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'));
select _t.check('A nao muda ativo',       (select ativo = true           from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'));
select _t.check('A nao muda tipo',        (select tipo = 'consultoria'   from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'));
select _t.check('A nao muda liberado',    (select liberado = false       from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'));
select _t.check('A nao muda plano',       (select plano = ''             from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'));
select _t.check('A nao muda exp_inicio/exp_fim', (select exp_inicio is null and exp_fim is null from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'));
select _t.check('A nao muda proximo_venc (update direto)',
  (select proximo_venc::text = (select v from _t.kv where k = 'venc_a') from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'));
-- bypass do GUC usado por enviar_comprovante (defesa em profundidade)
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select set_config('torun.comprovante', '1', true);
select _t.try($q$update public.perfis set proximo_venc = '2098-01-01' where id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$);
select set_config('torun.comprovante', '', true);
reset role;
select _t.noclaims();
select _t.check('A nao muda proximo_venc setando GUC torun.comprovante por conta propria',
  (select proximo_venc::text = (select v from _t.kv where k = 'venc_a') from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'),
  'PHASE12');

-- helper de reset do estado de A entre cenarios
create function _t.reset_a() returns void language plpgsql as $$
begin
  update public.perfis set proximo_venc = (select v::date from _t.kv where k = 'venc_a'), plano = '', ativo = true
   where id = 'aaaaaaaa-0000-0000-0000-00000000000a';
  delete from public.pagamentos where aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a';
end $$;
select _t.reset_a();

-- --- enviar_comprovante ---------------------------------------------
-- 1. arquivo inexistente
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select _t.throws('enviar_comprovante: arquivo inexistente e rejeitado',
  $q$select public.enviar_comprovante('aaaaaaaa-0000-0000-0000-00000000000a/nao_existe.pdf')$q$, 'PHASE12');
reset role;
select _t.noclaims();
select _t.reset_a();

-- 2. arquivo na pasta de outro usuario
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select _t.throws('enviar_comprovante: arquivo da pasta de B e rejeitado',
  $q$select public.enviar_comprovante('bbbbbbbb-0000-0000-0000-00000000000b/real.pdf')$q$);
select _t.throws('enviar_comprovante: arquivo sem prefixo de uid e rejeitado',
  $q$select public.enviar_comprovante('real1.pdf')$q$);
select _t.throws('enviar_comprovante: null e rejeitado',
  $q$select public.enviar_comprovante(null)$q$);

-- 3. envio valido, depois repetido
select _t.nothrows('enviar_comprovante: arquivo existente do proprio A e aceito',
  $q$select public.enviar_comprovante('aaaaaaaa-0000-0000-0000-00000000000a/real1.pdf')$q$);
reset role;
select _t.noclaims();
select _t.check('enviar_comprovante cria pagamento com status enviado (nao aprovado)',
  (select count(*) from public.pagamentos where aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a' and status = 'enviado') = 1);
select _t.check('enviar_comprovante (1x) NAO avanca proximo_venc sem aprovacao',
  (select proximo_venc::text = (select v from _t.kv where k = 'venc_a') from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'), 'PHASE12');
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select _t.try($q$select public.enviar_comprovante('aaaaaaaa-0000-0000-0000-00000000000a/real1.pdf')$q$);
select _t.try($q$select public.enviar_comprovante('aaaaaaaa-0000-0000-0000-00000000000a/real1.pdf')$q$);
reset role;
select _t.noclaims();
select _t.check('enviar_comprovante repetido (3x) NAO soma meses em proximo_venc',
  (select proximo_venc::text = (select v from _t.kv where k = 'venc_a') from public.perfis where id = 'aaaaaaaa-0000-0000-0000-00000000000a'), 'PHASE12');
select _t.check('enviar_comprovante repetido do mesmo arquivo nao duplica pagamento pendente',
  (select count(*) from public.pagamentos where aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a' and arquivo = 'aaaaaaaa-0000-0000-0000-00000000000a/real1.pdf') <= 1, 'PHASE12');
select _t.reset_a();

-- 4. A nao se auto-aprova nem insere pagamento direto
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select _t.throws('A nao insere pagamentos direto (so via RPC)',
  $q$insert into public.pagamentos(aluno_id, arquivo, status) values ('aaaaaaaa-0000-0000-0000-00000000000a', 'x', 'aprovado')$q$);
select _t.check('A nao altera status de pagamento (0 linhas)',
  _t.rowcount($q$update public.pagamentos set status = 'aprovado' where aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$) <= 0);

-- --- avaliacoes: inserts ----------------------------------------------
select _t.throws('avaliacao origem=gold + pag_status=aprovado + valor=0 por nao-Gold e rejeitada',
  $q$insert into public.avaliacoes(aluno_id, origem, modelo, pag_status, valor, status)
     values ('aaaaaaaa-0000-0000-0000-00000000000a', 'gold', 'completa', 'aprovado', 0, 'enviado')$q$);
select _t.throws('avaliacao compra sem comprovante e rejeitada',
  $q$insert into public.avaliacoes(aluno_id, origem, modelo) values ('aaaaaaaa-0000-0000-0000-00000000000a', 'compra', 'completa')$q$);
select _t.throws('avaliacao com comprovante inexistente e rejeitada',
  $q$insert into public.avaliacoes(aluno_id, origem, modelo, comprovante_path)
     values ('aaaaaaaa-0000-0000-0000-00000000000a', 'compra', 'completa', 'aaaaaaaa-0000-0000-0000-00000000000a/nao_existe.pdf')$q$, 'PHASE12');
select _t.throws('avaliacao com comprovante que so existe no bucket comprovantes e rejeitada',
  $q$insert into public.avaliacoes(aluno_id, origem, modelo, comprovante_path)
     values ('aaaaaaaa-0000-0000-0000-00000000000a', 'compra', 'completa', 'aaaaaaaa-0000-0000-0000-00000000000a/so_em_comprovantes.pdf')$q$, 'PHASE12');
select _t.throws('avaliacao com comprovante da pasta de B e rejeitada',
  $q$insert into public.avaliacoes(aluno_id, origem, modelo, comprovante_path)
     values ('aaaaaaaa-0000-0000-0000-00000000000a', 'compra', 'completa', 'bbbbbbbb-0000-0000-0000-00000000000b/real.pdf')$q$);
select _t.throws('avaliacao forjada (aluno_id=B, aprovado, sem comprovante) e rejeitada',
  $q$insert into public.avaliacoes(aluno_id, origem, modelo, pag_status, valor, status, nota)
     values ('bbbbbbbb-0000-0000-0000-00000000000b', 'compra', 'completa', 'aprovado', 0, 'analisada', 10)$q$);
reset role;
select _t.noclaims();

set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select _t.nothrows('avaliacao compra com comprovante valido e aceita',
  $q$insert into public.avaliacoes(id, aluno_id, origem, modelo, pag_status, valor, status, nota, pontuacao, mensagem, comprovante_path)
     values ('a0000000-0000-0000-0000-0000000000f2', 'bbbbbbbb-0000-0000-0000-00000000000b', 'compra', 'completa', 'aprovado', 0, 'analisada', 10, 99, 'forjado',
             'aaaaaaaa-0000-0000-0000-00000000000a/real1.pdf')$q$);
reset role;
select _t.noclaims();
select _t.check('avaliacao: aluno_id forcado para o proprio A',
  (select aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a' from public.avaliacoes where id = 'a0000000-0000-0000-0000-0000000000f2'));
select _t.check('avaliacao: pag_status forcado para enviado (nao aprovado)',
  (select pag_status = 'enviado' from public.avaliacoes where id = 'a0000000-0000-0000-0000-0000000000f2'));
select _t.check('avaliacao: valor vem da config (100), nao do cliente',
  (select valor = 100 from public.avaliacoes where id = 'a0000000-0000-0000-0000-0000000000f2'));
select _t.check('avaliacao: status/nota/pontuacao/mensagem do cliente descartados',
  (select status = 'enviado' and nota is null and pontuacao is null and mensagem is null from public.avaliacoes where id = 'a0000000-0000-0000-0000-0000000000f2'));

-- Gold: primeira vale e e normalizada; segunda e rejeitada
update public.perfis set plano = 'Gold', ativo = true where id = 'aaaaaaaa-0000-0000-0000-00000000000a';
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select _t.nothrows('Gold ativo: 1a avaliacao gold aceita',
  $q$insert into public.avaliacoes(id, aluno_id, origem, modelo, pag_status, valor)
     values ('a0000000-0000-0000-0000-0000000000f3', 'aaaaaaaa-0000-0000-0000-00000000000a', 'gold', 'simples', 'aprovado', 77)$q$);
select _t.throws('Gold ativo: 2a avaliacao gold no periodo e rejeitada',
  $q$insert into public.avaliacoes(aluno_id, origem, modelo) values ('aaaaaaaa-0000-0000-0000-00000000000a', 'gold', 'completa')$q$);
reset role;
select _t.noclaims();
select _t.check('Gold: pag_status=isento e valor=0 definidos pelo servidor',
  (select pag_status = 'isento' and valor = 0 from public.avaliacoes where id = 'a0000000-0000-0000-0000-0000000000f3'));
select _t.reset_a();

-- --- avaliacoes: update / delete --------------------------------------
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select _t.check('A nao atualiza avaliacao propria (aprovar pagamento/nota)',
  _t.rowcount($q$update public.avaliacoes set pag_status = 'aprovado', nota = 10 where aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$) <= 0);
select _t.check('A nao apaga avaliacao de B',
  _t.rowcount($q$delete from public.avaliacoes where id = 'b0000000-0000-0000-0000-000000000001'$q$) <= 0);
select _t.check('A nao apaga propria avaliacao paga (compra, enviado)',
  _t.rowcount($q$delete from public.avaliacoes where id = 'a0000000-0000-0000-0000-000000000001'$q$) <= 0);
select _t.check('A apaga propria avaliacao recusada (controle positivo)',
  _t.rowcount($q$delete from public.avaliacoes where id = 'a0000000-0000-0000-0000-000000000002'$q$) = 1);
reset role;
select _t.noclaims();
select _t.check('avaliacao de B continua existindo',
  (select count(*) from public.avaliacoes where id = 'b0000000-0000-0000-0000-000000000001') = 1);

-- --- registros / recordes / calendario com ids de outro aluno ----------
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select _t.throws('registro com treino_id de OUTRO aluno e rejeitado',
  $q$insert into public.registros(aluno_id, treino_id, data) values ('aaaaaaaa-0000-0000-0000-00000000000a', 900002, current_date)$q$, 'PHASE12');
select _t.throws('registro com aluno_id de outro aluno e rejeitado',
  $q$insert into public.registros(aluno_id, data) values ('bbbbbbbb-0000-0000-0000-00000000000b', current_date)$q$);
select _t.nothrows('registro com treino_id proprio e aceito',
  $q$insert into public.registros(aluno_id, treino_id, data) values ('aaaaaaaa-0000-0000-0000-00000000000a', 900001, current_date)$q$);
select _t.throws('segundo registro para o mesmo treino e rejeitado (unique)',
  $q$insert into public.registros(aluno_id, treino_id, data) values ('aaaaaaaa-0000-0000-0000-00000000000a', 900001, current_date)$q$);
select _t.throws('update de registro para treino_id de OUTRO aluno e rejeitado',
  $q$update public.registros set treino_id = 900002 where aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$, 'PHASE12');
select _t.throws('registro com recorde_id de OUTRO aluno e rejeitado',
  $q$insert into public.registros(aluno_id, data, recorde_id) values ('aaaaaaaa-0000-0000-0000-00000000000a', current_date - 1, 900001)$q$, 'PHASE12');
select _t.throws('recorde com aluno_id de outro aluno e rejeitado',
  $q$insert into public.recordes(aluno_id, prova, distancia_km, tempo_seg, data) values ('bbbbbbbb-0000-0000-0000-00000000000b', '5 km', 5, 1000, current_date)$q$);
select _t.throws('calendario com aluno_id de outro aluno e rejeitado',
  $q$insert into public.calendario(aluno_id, nome, data) values ('bbbbbbbb-0000-0000-0000-00000000000b', 'prova', current_date)$q$);
select _t.throws('A nao cria treino (so treinador)',
  $q$insert into public.treinos(aluno_id, data) values ('aaaaaaaa-0000-0000-0000-00000000000a', current_date)$q$);

-- --- funcoes de treinador chamadas por aluno ----------------------------
select _t.throws('A nao executa iniciar_experiencia(B)',
  $q$select public.iniciar_experiencia('bbbbbbbb-0000-0000-0000-00000000000b')$q$);
select _t.throws('A nao executa importar_plano',
  $q$select public.importar_plano('x','Variados','',1,'[]'::jsonb)$q$);

-- --- storage -------------------------------------------------------------
select _t.check('A nao le comprovante de B', (select count(*) from storage.objects where name like 'bbbbbbbb-%') = 0);
select _t.throws('A nao sobe arquivo na pasta de B',
  $q$insert into storage.objects(bucket_id, name) values ('comprovantes', 'bbbbbbbb-0000-0000-0000-00000000000b/hack.pdf')$q$);
select _t.nothrows('A sobe arquivo na propria pasta',
  $q$insert into storage.objects(bucket_id, name) values ('comprovantes', 'aaaaaaaa-0000-0000-0000-00000000000a/novo.pdf')$q$);

-- --- em_dia -----------------------------------------------------------------
select _t.check('em_dia(proprio uid) funciona: A em dia = true', public.em_dia('aaaaaaaa-0000-0000-0000-00000000000a') = true);
select _t.check('em_dia(uid de B) NAO vaza o estado de B',
  _t.em_dia_nao_vaza('bbbbbbbb-0000-0000-0000-00000000000b'), 'PHASE12');
reset role;
select _t.noclaims();

-- =====================================================================
-- ALUNO B (simetria: B vencido nao ve os proprios treinos; nao enxerga A)
-- =====================================================================
set local role authenticated;
select _t.claims('bbbbbbbb-0000-0000-0000-00000000000b');
select _t.check('B (vencido) nao ve os proprios treinos', (select count(*) from public.treinos) = 0);
select _t.check('B nao ve avaliacoes de A', (select count(*) from public.avaliacoes where aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a') = 0);
select _t.check('B nao apaga avaliacao de A',
  _t.rowcount($q$delete from public.avaliacoes where aluno_id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$) <= 0);
reset role;
select _t.noclaims();

-- =====================================================================
-- TREINADOR (controle positivo)
-- =====================================================================
set local role authenticated;
select _t.claims('cccccccc-0000-0000-0000-00000000000c');
select _t.check('T ve todos os perfis', (select count(*) from public.perfis) = 3);
select _t.check('T libera B (ativo=false -> true -> efetivo)',
  _t.rowcount($q$update public.perfis set ativo = false, proximo_venc = current_date + 30 where id = 'bbbbbbbb-0000-0000-0000-00000000000b'$q$) = 1);
select _t.nothrows('T cria treino para A',
  $q$insert into public.treinos(aluno_id, data, titulo) values ('aaaaaaaa-0000-0000-0000-00000000000a', current_date + 1, 'novo')$q$);
select _t.check('T aprova avaliacao (update permitido)',
  _t.rowcount($q$update public.avaliacoes set pag_status = 'aprovado' where id = 'b0000000-0000-0000-0000-000000000001'$q$) = 1);
select _t.nothrows('T inicia experiencia de B',
  $q$select public.iniciar_experiencia('bbbbbbbb-0000-0000-0000-00000000000b')$q$);
reset role;
select _t.noclaims();
select _t.check('T: perfil de B virou experiencia e ativo',
  (select tipo = 'experiencia' and ativo from public.perfis where id = 'bbbbbbbb-0000-0000-0000-00000000000b'));

-- =====================================================================
-- ANON
-- =====================================================================
set local role anon;
select _t.claims(null, 'anon');
select _t.throws('anon nao le perfis', $q$select * from public.perfis$q$);
select _t.throws('anon nao executa enviar_comprovante', $q$select public.enviar_comprovante('x/y.pdf')$q$);
select _t.throws('anon nao executa e_treinador()', $q$select public.e_treinador()$q$, 'PHASE12');
select _t.throws('anon nao executa em_dia(uid)', $q$select public.em_dia('aaaaaaaa-0000-0000-0000-00000000000a')$q$, 'PHASE12');
select _t.throws('anon nao executa iniciar_experiencia(uid)', $q$select public.iniciar_experiencia('aaaaaaaa-0000-0000-0000-00000000000a')$q$);
reset role;
select _t.noclaims();

-- Varredura: nenhuma funcao SECURITY DEFINER do schema public pode ter EXECUTE para anon
select _t.check('anon sem EXECUTE em QUALQUER funcao SECURITY DEFINER de public (varredura)',
  not exists (select 1 from pg_proc p
              where p.pronamespace = 'public'::regnamespace and p.prosecdef
                and has_function_privilege('anon', p.oid, 'EXECUTE')), 'PHASE12');
select _t.check('PUBLIC sem EXECUTE em funcoes SECURITY DEFINER chamaveis via RPC (varredura)',
  not exists (select 1 from pg_proc p
              where p.pronamespace = 'public'::regnamespace and p.prosecdef and p.prorettype <> 'trigger'::regtype
                and has_function_privilege('anon', p.oid, 'EXECUTE')), 'PHASE12');

-- =====================================================================
-- FASE 7 (R3): colunas sensiveis de perfis so via RPC do treinador
-- =====================================================================
set local role authenticated;
select _t.claims('aaaaaaaa-0000-0000-0000-00000000000a');
select _t.throws('aluno nao da UPDATE direto em perfis.proximo_venc', $q$update public.perfis set proximo_venc = current_date + 365 where id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$, 'PHASE7');
select _t.throws('aluno nao da UPDATE direto em perfis.ativo', $q$update public.perfis set ativo = true where id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$, 'PHASE7');
select _t.throws('aluno nao da UPDATE direto em perfis.tipo', $q$update public.perfis set tipo = 'consultoria' where id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$, 'PHASE7');
select _t.nothrows('aluno ainda edita o proprio peso', $q$update public.perfis set peso_kg = 70 where id = 'aaaaaaaa-0000-0000-0000-00000000000a'$q$, 'PHASE7');
select _t.throws('aluno nao executa treinador_atualizar_perfil', $q$select public.treinador_atualizar_perfil('aaaaaaaa-0000-0000-0000-00000000000a', '{"liberado":true}'::jsonb)$q$, 'PHASE7');
reset role;
select _t.noclaims();

-- =====================================================================
-- Relatorio
-- =====================================================================
\o
\echo
\echo '=== RESULTADOS (FAIL em NOW = regressao; FAIL em PHASE12 = esperado antes das fases 1 e 2) ==='
select lpad(id::text, 3) as "#", phase,
       case when passed then 'ok'
            when phase = 'NOW' then 'FAIL  <-- REGRESSAO'
            when phase in ('PHASE12','PHASE7') then 'FAIL (esperado ate fases 1+2)'
            else 'FAIL (aberto)' end as resultado,
       name
from _t.res order by id;

select phase,
       count(*) filter (where passed) as ok,
       count(*) filter (where not passed) as falhas
from _t.res group by phase order by phase;

select set_config('_t.strict', :'strict', true);
do $$
declare n_now int; n_ph int;
begin
  select count(*) into n_now from _t.res where phase = 'NOW' and not passed;
  select count(*) into n_ph  from _t.res where phase in ('PHASE12','PHASE7') and not passed;
  if n_now > 0 then
    raise exception 'RLS: % caso(s) NOW falharam (regressao).', n_now;
  end if;
  if current_setting('_t.strict')::int = 1 and n_ph > 0 then
    raise exception 'RLS (strict): % caso(s) PHASE12 ainda falham.', n_ph;
  end if;
  raise notice 'RLS: nenhum caso NOW falhou. Casos PHASE12 pendentes: %', n_ph;
end $$;

rollback;
