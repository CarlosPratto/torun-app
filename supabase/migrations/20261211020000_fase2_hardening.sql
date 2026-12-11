-- FASE 2 - endurecimento do banco (A2, A7, A8, A6). Idempotente. Rodar DEPOIS da migracao da fase 1.
-- Nao recria em_dia nem funcoes da fase 1 (aprovar_pagamento, recusar_pagamento, enviar_comprovante).

begin;

-- ===== A2: EXECUTE nas funcoes do schema public =====
-- Allow-list para authenticated (RPC do app + funcoes usadas por politicas RLS):
--   e_treinador, em_dia   -> chamadas dentro de politicas RLS (treinos_ler usa em_dia(auth.uid())); precisam de execute
--   enviar_comprovante, iniciar_experiencia (sb.rpc no index.html), adaptar_plano, importar_plano, aprovar_pagamento, recusar_pagamento
--   _lbl,_r,_bloco_km,_bloco_seg,_adaptar_bloco -> helpers puros chamados por adaptar_plano/importar_plano
--     (SECURITY INVOKER), logo o chamador precisa de execute; sem dados, sem risco; revogados de public/anon.
-- Triggers (protege_*, novo_usuario, regra_avaliacao, venc_inicial): sem execute para ninguem (trigger nao exige).
do $$
declare f record;
  allow_auth text[] := array['e_treinador','em_dia','enviar_comprovante','iniciar_experiencia','adaptar_plano',
    'importar_plano','aprovar_pagamento','recusar_pagamento','_lbl','_r','_bloco_km','_bloco_seg','_adaptar_bloco'];
begin
  for f in
    select p.oid::regprocedure as sig, p.proname
    from pg_proc p
    where p.pronamespace = 'public'::regnamespace
      and p.prokind in ('f','p')
      and not exists (select 1 from pg_depend d where d.objid = p.oid and d.deptype = 'e')
  loop
    execute format('revoke execute on function %s from public, anon, authenticated', f.sig);
    if f.proname = any(allow_auth) then
      execute format('grant execute on function %s to authenticated', f.sig);
    end if;
  end loop;
end $$;

-- Funcoes futuras criadas pelo postgres no schema public nao nascem executaveis por anon/public
alter default privileges in schema public revoke execute on functions from public, anon;

-- ===== A7: search_path fixo nas funcoes auxiliares (assinaturas reais conferidas no pg_proc) =====
do $$
declare f record;
begin
  for f in
    select p.oid::regprocedure as sig from pg_proc p
    where p.pronamespace = 'public'::regnamespace
      and p.proname in ('_lbl','_r','_bloco_km','_bloco_seg','_adaptar_bloco')
  loop
    execute format('alter function %s set search_path = public', f.sig);
  end loop;
end $$;

-- ===== A8 perfis: grants por coluna + WITH CHECK =====
-- Aluno atualiza (index.html): nascimento, peso_kg, altura_cm.
-- Treinador atualiza: nome, plano, proximo_venc, liberado, tipo, ativo (+ altura_cm, proximo_venc).
-- Nao atualizados por nenhum fluxo do app: id, email, papel, criado_em, exp_inicio, exp_fim
--   (exp_* e papel so mudam via SECURITY DEFINER/postgres, ex.: iniciar_experiencia, novo_usuario).
-- As colunas de treinador continuam protegidas por trigger para nao-treinador
-- (protege_ativo: ativo/plano/proximo_venc/liberado; protege_tipo: tipo; protege_papel: papel).
-- Obs: 'nome' nao e protegido por trigger (comportamento ja existente; aluno pode editar o proprio nome).
revoke update on public.perfis from authenticated, anon;
grant update (nascimento, peso_kg, altura_cm, nome, plano, proximo_venc, liberado, tipo, ativo)
  on public.perfis to authenticated;

drop policy if exists perfis_editar on public.perfis;
create policy perfis_editar on public.perfis for update to authenticated
  using ((id = auth.uid()) or public.e_treinador())
  with check ((id = auth.uid()) or public.e_treinador());

-- ===== A8 avaliacoes: NENHUMA alteracao =====
-- Verificado em producao: avaliacoes_del_pago e avaliacoes_del_restrita sao RESTRICTIVE (AND com
-- avaliacoes_aluno_del), nao permissivas. A regra efetiva ja e a pretendida; unificar afrouxaria
-- (perderia origem<>'compra'). Achado A8 do relatorio era falso positivo.

-- ===== A8 registros: treino_id deve pertencer ao aluno =====
-- treinos.aluno_id e o dono. Treinador continua livre. USING inalterado.
drop policy if exists registros_aluno on public.registros;
create policy registros_aluno on public.registros for all to authenticated
  using ((aluno_id = auth.uid()) or public.e_treinador())
  with check (
    public.e_treinador()
    or (aluno_id = auth.uid()
        and (treino_id is null
             or exists (select 1 from public.treinos t where t.id = registros.treino_id and t.aluno_id = registros.aluno_id)))
  );

-- anon nao usa nenhuma tabela: remove privilegios sobrando (TRUNCATE/REFERENCES/TRIGGER; RLS ja barra o resto)
revoke truncate, references, trigger on all tables in schema public from anon;

commit;

-- ===== A6: tabelas de backup (NAO executar automaticamente) =====
-- Depois de confirmar que os backups nao sao mais necessarios (e exportar se quiser), descomente e rode manualmente:
-- drop table if exists public.bkp_biblioteca_20261210;
-- drop table if exists public.bkp_plano_treinos_20261210;
-- drop table if exists public.bkp_treinos_20261210;
