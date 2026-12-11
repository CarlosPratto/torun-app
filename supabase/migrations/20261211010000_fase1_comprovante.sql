-- FASE 1 / A1: aluno nao estende a propria mensalidade sem pagar.
-- Comprovante fica "enviado" (pendente) ate o treinador aprovar; enquanto isso o aluno
-- ganha prazo provisorio de ate 3 dias (nao cumulativo) SEM avancar proximo_venc.
-- Obs.: o status "pendente" do desenho original e o 'enviado' ja existente no check/app.
-- Idempotente. Nao altera dados existentes.

-- 1) Colunas -----------------------------------------------------------------
alter table public.perfis add column if not exists prazo_provisorio_ate date;
alter table public.pagamentos add column if not exists aprovado_em timestamptz;

-- 'adiantado' = o proximo_venc ja foi avancado na hora do envio (fluxo antigo).
-- Linhas existentes nascem true (nao avancar de novo ao aprovar); novas linhas, false.
do $$
begin
  if not exists (select 1 from information_schema.columns
                 where table_schema='public' and table_name='pagamentos' and column_name='adiantado') then
    alter table public.pagamentos add column adiantado boolean not null default true;
    alter table public.pagamentos alter column adiantado set default false;
  end if;
end $$;

-- 2) protege_ativo sem o GUC 'torun.comprovante' (forjavel). enviar_comprovante agora so grava
--    prazo_provisorio_ate, coluna SEM grant de UPDATE para authenticated (fase 2), entao nao precisa de bypass.
create or replace function public.protege_ativo()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is not null and not public.e_treinador()
     then
    new.ativo := old.ativo;
    new.plano := old.plano;
    new.proximo_venc := old.proximo_venc;
    new.liberado := old.liberado;
  end if;
  return new;
end; $$;

-- 3) em_dia considera o prazo provisorio ---------------------------------------
create or replace function public.em_dia(uid uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select coalesce((select case when tipo = 'experiencia'
                     then exp_fim is not null and (now() at time zone 'America/Sao_Paulo')::date <= exp_fim
                     else liberado or proximo_venc is null
                       or (now() at time zone 'America/Sao_Paulo')::date <= (proximo_venc + interval '1 month')::date
                       or (prazo_provisorio_ate is not null
                           and (now() at time zone 'America/Sao_Paulo')::date <= prazo_provisorio_ate) end
                   from perfis where id = case when public.e_treinador() then uid else auth.uid() end), true);
$$;
-- (A2) so o treinador consulta outro uid; os demais sempre consultam a si mesmos.

-- 4) enviar_comprovante: valida objeto, 1 pendente por vez, prazo provisorio ---
-- Retorna a data limite do acesso provisorio.
create or replace function public.enviar_comprovante(p_arquivo text)
returns date language plpgsql security definer set search_path = public as $$
declare v_ref date; v_hoje date := (now() at time zone 'America/Sao_Paulo')::date; v_prazo date;
begin
  if auth.uid() is null then raise exception 'Faça login.'; end if;
  if p_arquivo is null or split_part(p_arquivo, '/', 1) <> auth.uid()::text then raise exception 'Arquivo inválido.'; end if;
  if not exists (select 1 from storage.objects where bucket_id = 'comprovantes' and name = p_arquivo) then
    raise exception 'Arquivo não encontrado. Envie o comprovante novamente.';
  end if;
  select proximo_venc, prazo_provisorio_ate into v_ref, v_prazo from perfis where id = auth.uid() and papel = 'aluno';
  if not found then raise exception 'Perfil não encontrado.'; end if;
  if exists (select 1 from pagamentos where aluno_id = auth.uid() and status = 'enviado') then
    raise exception 'Você já tem um comprovante aguardando confirmação.';
  end if;
  insert into pagamentos(aluno_id, referencia, arquivo, status, adiantado)
    values (auth.uid(), v_ref, p_arquivo, 'enviado', false);
  -- nao cumulativo: so concede se nao ha prazo vigente; nunca passa de hoje+3
  if v_prazo is null or v_prazo < v_hoje then v_prazo := v_hoje + 3; end if;
  v_prazo := least(v_prazo, v_hoje + 3);
  update perfis set prazo_provisorio_ate = v_prazo where id = auth.uid();
  return v_prazo;
end; $$;

-- 5) aprovar / recusar (so treinador) -------------------------------------------
create or replace function public.aprovar_pagamento(p_id bigint)
returns date language plpgsql security definer set search_path = public as $$
declare p pagamentos%rowtype; v_novo date;
begin
  if not public.e_treinador() then raise exception 'Apenas o treinador.'; end if;
  select * into p from pagamentos where id = p_id for update;
  if not found then raise exception 'Pagamento não encontrado.'; end if;
  if p.status <> 'enviado' then raise exception 'Pagamento já foi conferido.'; end if;
  if p.adiantado then
    select proximo_venc into v_novo from perfis where id = p.aluno_id;  -- ja avancado (fluxo antigo)
  else
    select (coalesce(proximo_venc, (now() at time zone 'America/Sao_Paulo')::date) + interval '1 month')::date
      into v_novo from perfis where id = p.aluno_id;
    update perfis set proximo_venc = v_novo where id = p.aluno_id;
  end if;
  update perfis set prazo_provisorio_ate = null where id = p.aluno_id;
  update pagamentos set status = 'aprovado', aprovado_em = now() where id = p_id;
  return v_novo;
end; $$;

create or replace function public.recusar_pagamento(p_id bigint)
returns void language plpgsql security definer set search_path = public as $$
declare p pagamentos%rowtype;
begin
  if not public.e_treinador() then raise exception 'Apenas o treinador.'; end if;
  select * into p from pagamentos where id = p_id for update;
  if not found then raise exception 'Pagamento não encontrado.'; end if;
  if p.status <> 'enviado' then raise exception 'Pagamento já foi conferido.'; end if;
  update pagamentos set status = 'recusado' where id = p_id;
  if p.adiantado and p.referencia is not null then   -- desfaz avanço do fluxo antigo
    update perfis set proximo_venc = p.referencia where id = p.aluno_id;
  end if;
  update perfis set prazo_provisorio_ate = null where id = p.aluno_id;
end; $$;

-- 6) Permissoes -----------------------------------------------------------------
revoke execute on function public.enviar_comprovante(text) from public, anon;
revoke execute on function public.aprovar_pagamento(bigint) from public, anon;
revoke execute on function public.recusar_pagamento(bigint) from public, anon;
grant execute on function public.enviar_comprovante(text) to authenticated;
grant execute on function public.aprovar_pagamento(bigint) to authenticated;
grant execute on function public.recusar_pagamento(bigint) to authenticated;

-- 7) REVISAO MANUAL (leitura; nao executar UPDATE): comprovantes ja adiantados sem aprovacao
-- select p.id, p.aluno_id, pf.nome, p.referencia, pf.proximo_venc, p.criado_em, p.arquivo
--   from public.pagamentos p join public.perfis pf on pf.id = p.aluno_id
--  where p.status = 'enviado' and p.adiantado
--  order by p.criado_em;
