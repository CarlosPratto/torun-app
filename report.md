# Relatório de auditoria – To Run RP10s (torun-app) · estado atual

Data: 2026-12-19 · Revisão 4 (estado atual, após as PRs #1 a #4 e #19 em `main` e as migrações aplicadas no Supabase). A revisão 4 acrescenta a mudança de idiomas (PR #19) e um novo item (R8); os demais itens seguem como na revisão 3.
Escopo: repositório (`index.html`, `vercel.json`, `supabase/`, `tests/`) + projeto Supabase em produção (somente leitura: políticas RLS, funções, permissões de coluna, buckets e *advisors*). Nada foi alterado pela auditoria.

## Resumo

Dos 10 itens do primeiro relatório, **8 estão resolvidos, 1 segue aberto (senhas vazadas) e 1 é informativo**. O furo crítico (A1: aluno estender a mensalidade sem pagar) foi fechado e a proteção de colunas de `perfis` (R3) está ativa em produção. Restam configurações de painel e endurecimentos de baixo risco. A entrada de idiomas (PR #19) não mexeu no banco nem em permissões.

| # | Item original | Severidade | Estado |
|---|---------------|-----------|--------|
| A1 | `enviar_comprovante` estendia o vencimento sem validação | Alta | ✅ Corrigido |
| A2 | Funções `SECURITY DEFINER` expostas a `anon`/`authenticated` | Média | ✅ Corrigido |
| A3 | Sem cabeçalhos de segurança / CSP | Média | ✅ Corrigido (CSP ainda com `'unsafe-inline'`) |
| A4 | supabase-js sem versão fixa e sem SRI | Média | ✅ Corrigido |
| A5 | Senhas vazadas desligado; mínimo de 6 caracteres | Média | ⚠️ Aberto |
| A6 | Tabelas `bkp_*` em `public` | Baixa | ✅ Movidas para `backup_privado` |
| A7 | `search_path` mutável | Baixa | ✅ Corrigido |
| A8 | Políticas RLS a revisar | Baixa | ✅ Resolvido (R2 era falso positivo; R3 aplicado em produção) |
| A9 | Tipos de arquivo do bucket `avaliacoes` | Baixa | ✅ Corrigido |
| A10 | `config.js` público | Info | ✅ Esperado (sem `service_role`) |

## O que foi verificado como corrigido

- **A1** – `enviar_comprovante` agora: exige login; exige que o caminho comece com o `uid` do usuário; **confirma que o arquivo existe** em `storage.objects` (bucket `comprovantes`); bloqueia novo envio se já houver um comprovante `enviado`; e concede apenas **prazo provisório de no máximo 3 dias** (`prazo_provisorio_ate`). O vencimento só avança em `aprovar_pagamento`, que exige `e_treinador()`, bloqueia reaprovação (`status <> 'enviado'`) e limpa o prazo provisório. `recusar_pagamento` reverte pagamentos adiantados. O trigger `protege_ativo` deixou de ter a exceção `torun.comprovante`.
- **A2** – `anon` não executa mais nenhuma função de `public`. Funções de trigger (`novo_usuario`, `protege_*`, `regra_avaliacao`, `venc_inicial`) saíram do RPC também para `authenticated`. `em_dia(uid)` só respeita o `uid` informado se o chamador for treinador; para os demais usa `auth.uid()`. Continuam chamáveis por usuários logados, por necessidade: `e_treinador`, `em_dia`, `enviar_comprovante`, `aprovar_pagamento`, `recusar_pagamento`, `iniciar_experiencia`, `adaptar_plano`, `importar_plano` — todas as de escrita validam `e_treinador()` internamente.
- **A3** – `vercel.json` agora define CSP (`default-src 'self'`, `connect-src` restrito ao projeto Supabase, `frame-ancestors 'none'`, `object-src 'none'`, `base-uri`/`form-action 'self'`), HSTS (2 anos), `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff`, `Referrer-Policy` e `Permissions-Policy`.
- **A4** – `supabase-js@2.120.0` com `integrity` (SHA-384) e `crossorigin="anonymous"`.
- **A6/A7** – backups em `backup_privado` (ainda aparecem como INFO "RLS sem política", o que é o comportamento desejado); todas as funções com `search_path=public`.
- **A8 / R3** – `perfis_editar` com `WITH CHECK`; `registros_aluno` valida `treino_id` e `recorde_id` do aluno. Em 2026-12-14 foi aplicado o `revoke update (ativo, liberado, plano, proximo_venc, tipo) on public.perfis from authenticated` (conferido no banco): `authenticated` só atualiza direto `nome`, `nascimento`, `peso_kg`, `altura_cm` e `dias_treino`; o treinador altera os demais campos pela RPC `treinador_atualizar_perfil`, que valida `e_treinador()` e aceita só `nome, plano, proximo_venc, liberado, tipo, ativo`.
- **A9** – bucket `avaliacoes` com tipos de arquivo explícitos.
- **Extras positivos** – migrações versionadas em `supabase/migrations/` (baseline + fases 1, 2, 4, 6 e 7), testes de RLS em `tests/rls/`, e `docs/CONFIGURACAO_PAINEL.md` com os passos manuais.

## Itens em aberto (R2 e R3 já resolvidos, abaixo)

### R1 – Proteção contra senhas vazadas desligada (Média)
O *advisor* `auth_leaked_password_protection` continua ativo. Configuração no painel (Auth → Passwords); pode exigir plano Pro. Se indisponível, ao menos subir o mínimo de senha no servidor e no front (hoje 6 caracteres em `index.html`, fluxos de cadastro e redefinição). Recomenda-se também **MFA para a conta do treinador**, que enxerga todos os dados de saúde, vídeos e comprovantes.

### R2 – Políticas de DELETE em `avaliacoes` (Resolvido: era falso positivo)
Revisão posterior mostrou que `avaliacoes_del_pago` e `avaliacoes_del_restrita` são políticas **RESTRICTIVE** (combinadas com AND) e, junto de `avaliacoes_aluno_del` (PERMISSIVE, com `aluno_id = auth.uid()`), já exigem dono. O relatório anterior as tratou como permissivas por engano. Nenhuma mudança necessária.

### R3 – Permissões de coluna em `perfis` (Resolvido e aplicado)
Migração `20261211050000_fase7_perfis_colunas.sql` (RPC `treinador_atualizar_perfil` + revoke de UPDATE nas 5 colunas sensíveis). Aplicada em produção em duas etapas, para não quebrar o painel do treinador: a função primeiro (`fase7a`) e o `revoke` só depois do deploy do front no `main` (`fase7b`, 2026-12-14). Os triggers `protege_ativo`/`protege_tipo` continuam como segunda camada. Os casos de teste `PHASE7` em `tests/rls/rls_tests.sql` foram escritos mas **ainda não foram executados** (sem Postgres no ambiente da auditoria): rodar em uma branch de desenvolvimento do Supabase.

### R4 – Comprovantes: reuso de arquivo e repetição de prazo provisório (Baixa)
Não há unicidade em `pagamentos.arquivo`: o mesmo arquivo pode ser reenviado em meses diferentes (a conferência é visual, pelo treinador). Se o treinador recusa, o aluno pode reenviar e ganhar novos 3 dias provisórios, repetidamente. **Sugestão:** índice único em `pagamentos(arquivo)` e limite de recusas/envios por período.

### R5 – CSP ainda com `'unsafe-inline'` em scripts (Baixa/Info)
O JS do app é um bloco inline, então a CSP não bloqueia XSS por script inline caso apareça uma falha de escaping. Mitigado pelo uso consistente de `esc()` (146 usos, nenhum `eval`/`document.write`). Para endurecer de vez: mover o script para arquivo `.js` e remover `'unsafe-inline'` de `script-src`. O `connect-src` também permite `cdn.jsdelivr.net` e `storage.googleapis.com`; manter só se forem realmente usados (ex.: modelos/WASM de análise).

### R6 – Configurações de painel não verificáveis daqui (Média)
Confirmar manualmente (ver `docs/CONFIGURACAO_PAINEL.md`): MFA do treinador; CAPTCHA/Turnstile no cadastro (o link público `?experiencia` é alvo natural de abuso); SMTP próprio; *Redirect URLs* do Auth restritas ao domínio de produção; expiração/rotatividade de sessão; backups automáticos/PITR do projeto.

### R8 – Arquivos do repositório publicados no site (Baixa/Média, a confirmar)
O `vercel.json` só reescreve rotas que não existem como arquivo; arquivos da raiz do repositório costumam ser servidos como estão. Provavelmente ficam acessíveis por link: `report.md` (esta auditoria), `supabase.sql`, `docs/`, `tests/` e `supabase/migrations/`. Isso não expõe segredos (`config.js` só tem a chave pública), mas entrega um mapa do banco e das fraquezas conhecidas a quem procurar. **Confirmar:** abrir `/report.md` e `/supabase.sql` no site. **Correção:** `.vercelignore` com esses arquivos/pastas, ou mover o site para uma pasta `public/`. Mantidos públicos de propósito: `index.html`, `config.js`, `i18n.js`, `i18n-av.js`.

### R7 – LGPD e operação (Baixa/Produto)
O app trata dados de saúde (sono, dor, FC, peso), vídeos e comprovantes. Se forem ligados Strava ou Garmin (em estudo), entram dados de atividade e frequência cardíaca de terceiros e a política de privacidade passa a ser obrigatória. Faltam: política de privacidade e consentimento no cadastro, rotina de exportação/exclusão de dados do aluno, prazo de retenção de vídeos e cota de armazenamento por aluno (bucket de 50 MB por arquivo, sem limite total).

## Correção funcional feita durante a revisão
- **Ritmo invisível para o atleta:** treinos importados de planejamentos guardam só a porcentagem; o ritmo só aparecia no editor do treinador porque era calculado ali. A tela do atleta agora calcula ritmo e km/h a partir da % e das marcas/testes dele (mesma conta do editor) e mostra a marca de referência. Atleta sem marcas cadastradas continua vendo só a %. Entrou no PR #4. Conferido pelo usuário em produção.

## Funcionalidade nova desde a revisão 3
- **Idiomas (PR #19):** seletor Português / Español / English para o atleta (`i18n.js`) e avaliação da corrida traduzida (`i18n-av.js`); o treinador escolhe o idioma do relatório (tela, PDF e texto de WhatsApp). Impacto em segurança: baixo. O idioma fica só em `localStorage`; a tradução roda no navegador, sem serviço externo nem alteração de banco; os novos scripts vêm do próprio domínio (já permitido pela CSP). Os textos digitados pelo treinador não são traduzidos. Testado só com navegador automatizado e dados de exemplo.
- **Em estudo (nada implementado):** envio de treinos ao relógio Garmin e leitura de treinos feitos (Garmin/Strava). Depende de aprovação e de custo/regras de cada programa de desenvolvedores (o Strava passou a cobrar e restringe uso por treinadores; o Garmin exige empresa e pode estar com novos pedidos pausados). Exigirá uma função no Supabase para guardar os tokens (nunca no front).

## Melhorias não ligadas a segurança (continuam válidas)
- Dividir o `index.html` (~2.300 linhas) em módulos com bundler; isso também viabiliza a CSP estrita (R5).
- Adicionar `package.json`, lint e CI que rodem `tests/rls/rls_tests.sql` a cada PR; incluir casos para R2–R4.
- `Cache-Control: no-cache` global: usar arquivos versionados com cache longo e `no-cache` só no HTML.
- `select("*")` em `perfis`/listas: selecionar colunas e paginar; revisar índices (`registros(treino_id)`, `pagamentos(aluno_id)`, `avaliacoes(aluno_id)`, `calendario(aluno_id,data)`).
- PWA (manifest + service worker) para uso no celular e treino do dia offline.
- Acessibilidade do `dialog` (focus trap, retorno de foco) e rótulos de botões só-ícone.

## Ordem sugerida
1. R1 + MFA do treinador + R6 (painel; poucos minutos).
2. Executar os testes `tests/rls/rls_tests.sql` (incluindo `PHASE7`) em uma branch de desenvolvimento.
3. R8 (conferir e tirar arquivos internos do site) e R4 (índice único e limite de reenvio).
4. R5 e as melhorias estruturais (módulos, CI, PWA) conforme o roadmap.
5. R7 antes de crescer a base de alunos.

> Limitações: sem testes ofensivos dinâmicos contra produção; análise de XSS por busca de padrões e amostragem do front; configuração de Auth e SMTP não inspecionadas.
