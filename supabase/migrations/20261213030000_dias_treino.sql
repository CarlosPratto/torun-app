-- Dias da semana em que o aluno pode treinar (0 = segunda ... 6 = domingo, igual a plano_treinos.dia).
alter table public.perfis add column if not exists dias_treino smallint[] not null default '{}';
alter table public.perfis drop constraint if exists perfis_dias_treino_check;
alter table public.perfis add constraint perfis_dias_treino_check
  check (dias_treino <@ array[0,1,2,3,4,5,6]::smallint[] and cardinality(dias_treino) <= 7);
-- Aluno e treinador editam (a policy perfis_editar ja limita ao proprio perfil ou treinador).
grant update (dias_treino) on public.perfis to authenticated;
