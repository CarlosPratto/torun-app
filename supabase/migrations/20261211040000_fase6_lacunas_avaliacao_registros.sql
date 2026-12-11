-- FASE 6: duas lacunas que ficaram abertas nos testes de RLS.
-- (1) regra_avaliacao: comprovante_path precisa existir no storage (bucket 'avaliacoes', onde o app o envia).
-- (2) registros_aluno: recorde_id precisa ser de um recorde do mesmo aluno do registro.
-- Idempotente.

-- (1) ----------------------------------------------------------------------------
create or replace function public.regra_avaliacao()
returns trigger language plpgsql security definer set search_path = public as $$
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
  if not exists (select 1 from storage.objects where bucket_id = 'avaliacoes' and name = new.comprovante_path) then
    raise exception 'Comprovante não encontrado. Envie o comprovante do PIX novamente.'; end if;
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
end; $$;
-- funcao de trigger: sem execute para ninguem (mantem o estado da fase 2)
revoke execute on function public.regra_avaliacao() from public, anon, authenticated;

-- (2) ----------------------------------------------------------------------------
drop policy if exists registros_aluno on public.registros;
create policy registros_aluno on public.registros for all to authenticated
  using ((aluno_id = auth.uid()) or public.e_treinador())
  with check (
    public.e_treinador()
    or (aluno_id = auth.uid()
        and (treino_id is null
             or exists (select 1 from public.treinos t where t.id = registros.treino_id and t.aluno_id = registros.aluno_id))
        and (recorde_id is null
             or exists (select 1 from public.recordes r where r.id = registros.recorde_id and r.aluno_id = registros.aluno_id)))
  );
