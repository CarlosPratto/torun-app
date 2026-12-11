# Relatório de auditoria – To Run RP10s (torun-app) · estado atual

Data: 2026-12-11 · Revisão 2 (após as correções das PRs #1, #2 e #3 em `main`).
Escopo: repositório (`index.html`, `vercel.json`, `supabase/`, `tests/`) + projeto Supabase em produção (somente leitura: políticas RLS, funções, permissões de coluna, buckets e *advisors*). Nada foi alterado pela auditoria.

## Resumo

Dos 10 itens do primeiro relatório, **7 estão resolvidos, 2 parciais e 1 é informativo**. O furo crítico (A1: aluno estender a mensalidade sem pagar) foi fechado. Restam endurecimentos de baixo risco e configurações de painel que não consigo verificar daqui.

| # | Item original | Severidade | Estado |
|---|---------------|-----------|--------|
| A1 | `enviar_comprovante` estendia o vencimento sem validação | Alta | ✅ Corrigido |
| A2 | Funções `SECURITY DEFINER` expostas a `anon`/`authenticated` | Média | ✅ Corrigido |
| A3 | Sem cabeçalhos de segurança / CSP | Média | ✅ Corrigido (CSP ainda com `'unsafe-inline'`) |
| A4 | supabase-js sem versão fixa e sem SRI | Média | ✅ Corrigido |
| A5 | Senhas vazadas desligado; mínimo de 6 caracteres | Média | ⚠️ Aberto |
| A6 | Tabelas `bkp_*` em `public` | Baixa | ✅ Movidas para `backup_privado` |
| A7 | `search_path` mutável | Baixa | ✅ Corrigido |
| A8 | Políticas RLS a revisar | Baixa | ⚠️ Parcial |
| A9 | Tipos de arquivo do bucket `avaliacoes` | Baixa | ✅ Corrigido |
| A10 | `config.js` público | Info | ✅ Esperado (sem `service_role`) |

## O que foi verificado como corrigido

- **A1** – `enviar_comprovante` agora: exige login; exige que o caminho comece com o `uid` do usuário; **confirma que o arquivo existe** em `storage.objects` (bucket `comprovantes`); bloqueia novo envio se já houver um comprovante `enviado`; e concede apenas **prazo provisório de no máximo 3 dias** (`prazo_provisorio_ate`). O vencimento só avança em `aprovar_pagamento`, que exige `e_treinador()`, bloqueia reaprovação (`status <> 'enviado'`) e limpa o prazo provisório. `recusar_pagamento` reverte pagamentos adiantados. O trigger `protege_ativo` deixou de ter a exceção `torun.comprovante`.
- **A2** – `anon` não executa mais nenhuma função de `public`. Funções de trigger (`novo_usuario`, `protege_*`, `regra_avaliacao`, `venc_inicial`) saíram do RPC também para `authenticated`. `em_dia(uid)` só respeita o `uid` informado se o chamador for treinador; para os demais usa `auth.uid()`. Continuam chamáveis por usuários logados, por necessidade: `e_treinador`, `em_dia`, `enviar_comprovante`, `aprovar_pagamento`, `recusar_pagamento`, `iniciar_experiencia`, `adaptar_plano`, `importar_plano` — todas as de escrita validam `e_treinador()` internamente.
- **A3** – `vercel.json` agora define CSP (`default-src 'self'`, `connect-src` restrito ao projeto Supabase, `frame-ancestors 'none'`, `object-src 'none'`, `base-uri`/`form-action 'self'`), HSTS (2 anos), `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy` e `Permissions-Policy`.
- **A4** – `supabase-js@2.120.0` com `integrity` (SHA-384) e `crossorigin="anonymous"`.
- **A6/A7** – backups em `backup_privado` (ainda aparecem como INFO "RLS sem política", o que é o comportamento desejado); todas as funções com `search_path=public`.
- **A8 (parte)** – `perfis_editar` com `WITH CHECK`; `registros_aluno` agora valida que `treino_id` pertence ao aluno e que `recorde_id` pertence ao aluno.
- **A9** – bucket `avaliacoes` com tipos de arquivo explícitos.
- **Extras positivos** – migrações versionadas em `supabase/migrations/` (baseline + fases 1, 2, 4 e 6), testes de RLS em `tests/rls/`, e `docs/CONFIGURACAO_PAINEL.md` com os passos manuais.

## Itens ainda em aberto

### R1 – Proteção contra senhas vazadas desligada (Média)
O *advisor* `auth_leaked_password_protection` continua ativo. Configuração no painel (Auth → Passwords); pode exigir plano Pro. Se indisponível, ao menos subir o mínimo de senha no servidor e no front (hoje 6 caracteres em `index.html`, fluxos de cadastro e redefinição). Recomenda-se também **MFA para a conta do treinador**, que enxerga todos os dados de saúde, vídeos e comprovantes.

### R2 – Políticas de DELETE em `avaliacoes` sem checagem de dono (Baixa)
`avaliacoes_del_pago` (`e_treinador() OR pag_status IN ('isento','recusado','pendente')`) e `avaliacoes_del_restrita` (`e_treinador() OR origem <> 'compra' OR pag_status = 'recusado'`) não incluem `aluno_id = auth.uid()` e, sendo permissivas, são combinadas com OR junto de `avaliacoes_aluno_del`. Hoje a política de SELECT limita as linhas visíveis, então o impacto prático é pequeno, mas a intenção fica ambígua. **Sugestão:** unificar em uma única política de DELETE com `aluno_id = auth.uid()` explícito (ou treinador) e a regra de pagamento dentro dela.

### R3 – Permissões de coluna em `perfis` mais largas que o necessário (Baixa)
`authenticated` tem UPDATE em `ativo`, `liberado`, `plano`, `proximo_venc` e `tipo` (além de `nome`, `nascimento`, `peso_kg`, `altura_cm`). Os triggers `protege_ativo`/`protege_tipo` neutralizam alterações de não-treinadores, então não há exploração conhecida, mas a proteção depende de uma única camada. **Sugestão:** `revoke update (ativo, liberado, plano, proximo_venc, tipo) on public.perfis from authenticated` e mover as alterações do treinador para RPC ou para um papel com permissão própria (cuidado: o treinador também usa o papel `authenticated`, então isso exige RPCs `SECURITY DEFINER` para essas edições).

### R4 – Comprovantes: reuso de arquivo e repetição de prazo provisório (Baixa)
Não há unicidade em `pagamentos.arquivo`: o mesmo arquivo pode ser reenviado em meses diferentes (a conferência é visual, pelo treinador). Se o treinador recusa, o aluno pode reenviar e ganhar novos 3 dias provisórios, repetidamente. **Sugestão:** índice único em `pagamentos(arquivo)` e limite de recusas/envios por período.

### R5 – CSP ainda com `'unsafe-inline'` em scripts (Baixa/Info)
O JS do app é um bloco inline, então a CSP não bloqueia XSS por script inline caso apareça uma falha de escaping. Mitigado pelo uso consistente de `esc()` (146 usos, nenhum `eval`/`document.write`). Para endurecer de vez: mover o script para arquivo `.js` e remover `'unsafe-inline'` de `script-src`. O `connect-src` também permite `cdn.jsdelivr.net` e `storage.googleapis.com`; manter só se forem realmente usados (ex.: modelos/WASM de análise).

### R6 – Configurações de painel não verificáveis daqui (Média)
Confirmar manualmente (ver `docs/CONFIGURACAO_PAINEL.md`): MFA do treinador; CAPTCHA/Turnstile no cadastro (o link público `?experiencia` é alvo natural de abuso); SMTP próprio; *Redirect URLs* do Auth restritas ao domínio de produção; expiração/rotatividade de sessão; backups automáticos/PITR do projeto.

### R7 – LGPD e operação (Baixa/Produto)
O app trata dados de saúde (sono, dor, FC, peso), vídeos e comprovantes. Faltam: política de privacidade e consentimento no cadastro, rotina de exportação/exclusão de dados do aluno, prazo de retenção de vídeos e cota de armazenamento por aluno (bucket de 50 MB por arquivo, sem limite total).

## Melhorias não ligadas a segurança (continuam válidas)
- Dividir o `index.html` (~2.300 linhas) em módulos com bundler; isso também viabiliza a CSP estrita (R5).
- Adicionar `package.json`, lint e CI que rodem `tests/rls/rls_tests.sql` a cada PR; incluir casos para R2–R4.
- `Cache-Control: no-cache` global: usar arquivos versionados com cache longo e `no-cache` só no HTML.
- `select("*")` em `perfis`/listas: selecionar colunas e paginar; revisar índices (`registros(treino_id)`, `pagamentos(aluno_id)`, `avaliacoes(aluno_id)`, `calendario(aluno_id,data)`).
- PWA (manifest + service worker) para uso no celular e treino do dia offline.
- Acessibilidade do `dialog` (focus trap, retorno de foco) e rótulos de botões só-ícone.

## Ordem sugerida
1. R1 + MFA do treinador + R6 (painel; poucos minutos).
2. R2 e R3 (uma migração curta, com testes em `tests/rls`).
3. R4 (índice único e limite de reenvio).
4. R5 e as melhorias estruturais (módulos, CI, PWA) conforme o roadmap.
5. R7 antes de crescer a base de alunos.

> Limitações: sem testes ofensivos dinâmicos contra produção; análise de XSS por busca de padrões e amostragem do front; configuração de Auth e SMTP não inspecionadas.
