# Testes de RLS / regras do banco

**NUNCA rode estes testes em producao.** Use uma branch de desenvolvimento do
Supabase, o Supabase local, ou um Postgres descartavel.

## O que existe

| Arquivo | Funcao |
|---|---|
| `supabase/migrations/00000000000000_baseline.sql` | Estado de producao do schema `public` (tabelas, constraints, indices, funcoes, triggers, RLS/politicas, grants, buckets e politicas de `storage.objects`) antes das fases 1 e 2. Sem dados e sem as tabelas `bkp_*`. |
| `tests/rls/rls_tests.sql` | Suite de testes (SQL puro, harness proprio, sem pgTAP). Roda dentro de `BEGIN ... ROLLBACK`. |
| `tests/rls/00_local_stubs.sql` | So para Postgres comum: cria roles `anon/authenticated/service_role`, `auth.users`, `auth.uid()`, `storage.*` minimos. **Nao usar em Supabase.** |

Atores: aluno A (em dia), aluno B (vencido), treinador T, e `anon`. Troca de
identidade via `set local role` + `set_config('request.jwt.claims', ...)`.

## Como rodar

### A) Branch de desenvolvimento do Supabase
1. Crie uma branch (painel ou `supabase branches create`); ela aplica as migracoes de `supabase/migrations/` (o baseline entra primeiro).
2. Rode:
   ```
   psql "$BRANCH_DB_URL" -v ON_ERROR_STOP=1 -f tests/rls/rls_tests.sql
   ```
   (adicione `-v strict=1` para exigir tambem os casos PHASE12).

### B) Supabase local
```
supabase start && supabase db reset      # aplica as migracoes
psql postgresql://postgres:postgres@127.0.0.1:54322/postgres -v ON_ERROR_STOP=1 -f tests/rls/rls_tests.sql
```

### C) Postgres comum (validado com PG16)
```
createdb torun_test
psql -d torun_test -v ON_ERROR_STOP=1 -f tests/rls/00_local_stubs.sql
psql -d torun_test -v ON_ERROR_STOP=1 -f supabase/migrations/00000000000000_baseline.sql
psql -d torun_test -v ON_ERROR_STOP=1 -f tests/rls/rls_tests.sql
```
Para testar as fases 1 e 2, aplique antes os arquivos `supabase/migrations/20261211*.sql`.

Protecao: o script aborta se `auth.users` tiver qualquer linha. Os selects auxiliares
sao silenciados com `\o /dev/null` (Linux/macOS).

## Como ler o resultado

Cada caso tem uma fase:

- `NOW`: deve passar com o schema atual. Falha = regressao (o script sai com erro).
- `PHASE12`: so passa depois das fases 1 e 2. **Hoje e esperado falhar.** Com `-v strict=1`, falha vira erro.
- `OPEN`: lacuna extra sem fase definida (defesa em profundidade).

Resultado esperado contra o baseline: `NOW 60 ok / 0 falhas`, `PHASE12 0 ok / 13 falhas`, `OPEN 0 / 1`.
Depois das fases 1 e 2 espera-se `PHASE12` tudo ok (os casos que passarem saem de "esperado falhar").

Casos PHASE12 atuais: GUC `torun.comprovante` forjavel pelo proprio aluno; `enviar_comprovante` aceita arquivo
inexistente, avanca `proximo_venc` sem aprovacao e soma meses a cada chamada repetida; avaliacao com
`comprovante_path` inexistente; registro com `treino_id` de outro aluno (insert e update);
`anon` com EXECUTE em `e_treinador`/`em_dia`/funcoes SECURITY DEFINER; `em_dia(uid de outro)` revela o estado.
Caso OPEN: `registros.recorde_id` de outro aluno.

## Observacoes
- Os testes que "devem ser rejeitados" rodam em subtransacao e sao desfeitos se, indevidamente, tiverem sucesso, para nao contaminar os demais casos.
- O baseline omite o privilegio `MAINTAIN` (so PG17) e mantem os grants de `anon` (TRUNCATE/REFERENCES/TRIGGER) como estao em producao.
