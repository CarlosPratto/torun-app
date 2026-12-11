-- FASE 7 (R3): reduz o UPDATE direto em public.perfis.
-- Antes: 'authenticated' podia dar UPDATE em ativo, liberado, plano, proximo_venc e tipo; so os triggers
-- (protege_ativo / protege_tipo) impediam o aluno. Agora o privilegio de coluna tambem e revogado e
-- o treinador usa a RPC treinador_atualizar_perfil (SECURITY DEFINER, valida e_treinador()).
-- R2 (avaliacoes_del_pago / avaliacoes_del_restrita): sao politicas RESTRICTIVE (combinadas com AND),
-- portanto ja exigem aluno_id via avaliacoes_aluno_del. Nenhuma mudanca necessaria.
-- Idempotente.

create or replace function public.treinador_atualizar_perfil(p_id uuid, p_campos jsonb)
returns void language plpgsql security definer set search_path = public as $$
begin
  if not public.e_treinador() then raise exception 'Apenas o treinador.'; end if;
  if p_campos is null or jsonb_typeof(p_campos) <> 'object' then raise exception 'Campos invalidos.'; end if;
  if exists (select 1 from jsonb_object_keys(p_campos) k
             where k not in ('nome','plano','proximo_venc','liberado','tipo','ativo')) then
    raise exception 'Campo nao permitido.';
  end if;
  update public.perfis set
    nome         = case when p_campos ? 'nome'         then p_campos->>'nome'                    else nome end,
    plano        = case when p_campos ? 'plano'        then p_campos->>'plano'                   else plano end,
    proximo_venc = case when p_campos ? 'proximo_venc' then (p_campos->>'proximo_venc')::date    else proximo_venc end,
    liberado     = case when p_campos ? 'liberado'     then (p_campos->>'liberado')::boolean     else liberado end,
    tipo         = case when p_campos ? 'tipo'         then p_campos->>'tipo'                    else tipo end,
    ativo        = case when p_campos ? 'ativo'        then (p_campos->>'ativo')::boolean        else ativo end
  where id = p_id;
  if not found then raise exception 'Perfil nao encontrado.'; end if;
end; $$;
revoke execute on function public.treinador_atualizar_perfil(uuid, jsonb) from public, anon;
grant execute on function public.treinador_atualizar_perfil(uuid, jsonb) to authenticated;

revoke update (ativo, liberado, plano, proximo_venc, tipo) on public.perfis from authenticated;
