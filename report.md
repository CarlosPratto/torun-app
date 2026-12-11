# Relatório de auditoria – To Run RP10s (torun-app)

Data: 2026-12-11 · Escopo: repositório (`index.html`, `config.js`, `supabase.sql`, `vercel.json`) + projeto Supabase em produção (consultas somente de leitura: políticas RLS, funções, buckets e *advisors*). **Nada foi alterado.**

## Resumo executivo

A base de segurança é boa para um app deste porte: RLS ativo em todas as tabelas, buckets privados, chave `service_role` ausente, `esc()` aplicado de forma consistente nas interpolações em `innerHTML`, triggers protegendo `papel`, `ativo`, `tipo` e `liberado`. O principal risco real é **de negócio**: o aluno consegue se "pagar" sozinho (item A1). O restante são endurecimentos e dívida técnica.

| # | Severidade | Tema |
|---|-----------|------|
| A1 | **Alta** | `enviar_comprovante` estende o vencimento sem validar nada e sem limite |
| A2 | Média | Funções `SECURITY DEFINER` executáveis por `anon`/`authenticated` via RPC |
| A3 | Média | Sem cabeçalhos de segurança / CSP na Vercel |
| A4 | Média | Scripts de CDN sem versão fixa e sem SRI |
| A5 | Média | Proteção contra senhas vazadas desligada; senha mínima de 6 |
| A6 | Baixa | Tabelas `bkp_*` esquecidas em `public` |
| A7 | Baixa | `search_path` mutável em 5 funções |
| A8 | Baixa | Políticas sem `WITH CHECK` explícito / sobrepostas |
| A9 | Baixa | Bucket `avaliacoes` aceita `video/*`, `image/*`, `audio/*` sem restrição fina |
| A10 | Info | Exposição de dados em `config.js` (esperado, mas confirmar) |

---

## Vulnerabilidades

### A1 – Aluno pode estender a própria mensalidade sem pagar (Alta)
`public.enviar_comprovante(p_arquivo text)` (SECURITY DEFINER, executável por qualquer `authenticated`):
- só confere que o caminho começa com `auth.uid()`; **não verifica que o arquivo existe** no bucket `comprovantes`;
- insere em `pagamentos` e **já avança `proximo_venc` +1 mês imediatamente**, sem aprovação do treinador;
- não há limite de chamadas: cada `rpc('enviar_comprovante', {p_arquivo: '<meu-uid>/x.png'})` soma um mês.

Efeito: `em_dia()` fica sempre verdadeiro e o bloqueio por atraso (`treinos_ler`) deixa de valer; qualquer aluno pode manter acesso eterno com uma chamada via console.
**Sugestão:** verificar `exists(select 1 from storage.objects where bucket_id='comprovantes' and name=p_arquivo)`; limitar a um comprovante pendente por referência; só avançar `proximo_venc` quando o treinador aprovar (`pagamentos.status='aprovado'`), ou conceder prazo provisório limitado e não cumulativo.

### A2 – Funções SECURITY DEFINER expostas por RPC (Média)
Advisors do Supabase (lints 0028/0029) e checagem direta: `anon` e `authenticated` podem executar `e_treinador`, `em_dia(uid)`, `iniciar_experiencia`, `novo_usuario`, `protege_*`, `regra_avaliacao` em `/rest/v1/rpc/...`.
- `em_dia(uid)` aceita **qualquer uuid**: permite a qualquer pessoa (inclusive anônima) consultar se outro usuário está em dia (vazamento leve de informação).
- `iniciar_experiencia` valida `e_treinador()` internamente (ok), mas não precisa estar exposta a `anon`.
- Funções de trigger não deveriam ser chamáveis por RPC.
**Sugestão:** `revoke execute ... from public, anon` em todas; manter para `authenticated` apenas `e_treinador`, `enviar_comprovante`, `iniciar_experiencia`, `adaptar_plano`, `importar_plano`; fazer `em_dia` ignorar o parâmetro quando o chamador não for treinador (usar `auth.uid()`). Considerar mover funções de apoio para um schema não exposto.

### A3 – Sem cabeçalhos de segurança (Média)
`vercel.json` define apenas `Cache-Control`. Faltam `Content-Security-Policy`, `X-Content-Type-Options: nosniff`, `Referrer-Policy`, `Permissions-Policy`, `Strict-Transport-Security`, e `frame-ancestors`/`X-Frame-Options` (clickjacking). O app é um único `<script>` inline grande, o que dificulta uma CSP restritiva (exigiria `'unsafe-inline'` ou nonce/hash).
**Sugestão:** adicionar os cabeçalhos; CSP com `connect-src` limitado ao projeto Supabase, `script-src` com hash/nonce ou mover o JS para arquivo `.js` externo.

### A4 – Dependências de CDN sem pin nem SRI (Média)
`https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2/...` carrega "a última 2.x" sem `integrity`. Um comprometimento do pacote/CDN teria acesso ao token de sessão de todos os usuários (sessão fica em `localStorage`).
**Sugestão:** fixar versão exata e usar `integrity` + `crossorigin`, ou empacotar a dependência (Vite/esbuild) e servir do próprio domínio.

### A5 – Política de senhas fraca (Média)
- *Leaked password protection* desligada (advisor `auth_leaked_password_protection`).
- Front só exige ≥ 6 caracteres (`index.html`, fluxo `cad` e `nova`); o mínimo real vale no servidor, então ajuste também em Auth → Providers → Email.
**Sugestão:** ativar a proteção, subir mínimo para 8–10, avaliar MFA para a conta do treinador (conta com acesso a todos os dados de saúde/pagamento).

### A6 – Tabelas de backup em produção (Baixa)
`bkp_biblioteca_20261210`, `bkp_plano_treinos_20261210`, `bkp_treinos_20261210` estão em `public` com RLS ligado e sem políticas (bloqueadas na prática, mas expostas ao schema da API e contendo dados reais).
**Sugestão:** exportar e apagar, ou mover para schema privado; lembrar de conceder/revogar `grant ... on all tables` (o `supabase.sql` concede a `authenticated` em *todas* as tabelas — só RLS protege).

### A7 – `search_path` mutável (Baixa)
`_lbl`, `_r`, `_bloco_km`, `_bloco_seg`, `_adaptar_bloco` sem `set search_path`. São invokers, risco baixo; corrigir por higiene (`alter function ... set search_path = public`).

### A8 – Políticas RLS: pontos de atenção (Baixa)
- `perfis_editar` (UPDATE) sem `WITH CHECK` explícito; hoje herda o `USING`, mas o aluno edita **qualquer coluna** da própria linha e a proteção depende de 4 triggers. Qualquer coluna nova sensível (ex.: preços, `exp_*`) fica vulnerável até alguém lembrar de proteger. **Sugestão:** `REVOKE UPDATE` de coluna para `authenticated` e conceder só `nome, nascimento, peso_kg, altura_cm`, ou trocar por RPC.
- `avaliacoes`: duas políticas DELETE sobrepostas (`avaliacoes_del_pago`, `avaliacoes_del_restrita`) — como são permissivas, valem em **OR**; o efeito pode ser mais permissivo que o pretendido (ex.: aluno apagar avaliação com `pag_status='pendente'` e `origem='compra'`). Revisar a intenção e unificar.
- `avaliacoes_aluno_ins`: o aluno insere a linha; o trigger `regra_avaliacao` valida preço/origem. Recomendo teste automatizado tentando inserir `pag_status='aprovado'`, `valor=0`, `origem='gold'`.
- `registros_aluno` permite ao aluno `ALL` (inclusive alterar `treino_id` para treino de outro aluno, sem checar dono). Adicionar verificação de que o `treino_id` pertence ao `aluno_id`.
- `config_avaliacao`/`config_experiencia` legíveis por todos (preços/PIX): provavelmente intencional.

### A9 – Upload no Storage (Baixa)
`avaliacoes` aceita `video/*`, `image/*`, `audio/*`, `application/pdf` até 50 MB por arquivo, sem cota por usuário. Um aluno pode encher o storage. O front deveria também validar tipo/tamanho. Sugestão: cota/contagem por aluno e lista de MIMEs explícita (sem `image/svg+xml`).

### A10 – `config.js` público (Info)
URL e chave `sb_publishable_…` são públicas por desenho e estão corretas (sem `service_role`). A segurança depende 100% de RLS/funções — por isso A1, A2, A8 importam. O número de WhatsApp do treinador também fica público (aceitável, mas é dado pessoal).

---

## Pontos positivos verificados
- RLS ativo em 100% das tabelas; todas as tabelas do app com políticas.
- Buckets `comprovantes` e `avaliacoes` privados, acesso por pasta `{uid}/` e treinador; URLs assinadas para abrir arquivos.
- Funções SECURITY DEFINER com `search_path` fixo (exceto as 5 auxiliares).
- Triggers impedem auto-promoção a treinador, auto-liberação, troca de plano/vencimento/tipo.
- Links externos com `rel="noopener"`; links de materiais só aceitam `https://`.
- `esc()` usado em 146 pontos; nenhuma `eval`/`document.write` encontrada.
- `supabase.sql` e `config.js` sem segredos.

## Melhorias (não-segurança)

**Arquitetura / manutenção**
1. `index.html` tem ~2.300 linhas num único bloco de script, HTML via template strings e handlers `onclick` atribuídos manualmente. Dividir em módulos (`auth`, `treinos`, `coach`, `avaliacao`…) e adotar um bundler traria testabilidade e permitiria CSP estrita.
2. **Migrações fora do repositório**: `supabase.sql` já está desatualizado (comentários dizem "aplicadas pela migração X no Supabase"; funções `enviar_comprovante`, `em_dia`, `iniciar_experiencia`, `regra_avaliacao`, bucket e políticas de storage não existem no repo). Adotar Supabase CLI (`supabase/migrations/`) e versionar tudo; sem isso não há como recriar o ambiente nem revisar mudanças.
3. Sem `package.json`, testes, CI nem lint. Criar ao menos um teste de RLS (pgTAP ou script com dois usuários) cobrindo A1/A8.
4. Há 17 ocorrências de `console.*`/`confirm()`/`prompt()`/catch vazio; padronizar tratamento de erros e feedback ao usuário (toast) e logar falhas.

**Desempenho / UX**
5. `Cache-Control: no-cache` global força revalidação de tudo; usar nomes versionados + cache longo para JS/CSS e `no-cache` só para o HTML.
6. Fontes do Google carregadas sem `font-display` explícito além de `swap` — ok — mas considerar *self-host* (privacidade/LGPD e CSP mais simples).
7. Sem PWA (manifest/service worker): para um app de atleta usado no celular, instalar na tela inicial e funcionar offline para o treino do dia seria um ganho claro.
8. Consultas com `select("*")` em `perfis` e tabelas grandes; selecionar só as colunas necessárias e paginar listas (treinos/registros/avaliações) conforme o volume cresce. Verificar índices para `registros(treino_id)`, `pagamentos(aluno_id)`, `avaliacoes(aluno_id)`, `calendario(aluno_id,data)`.
9. Acessibilidade: revisar contraste, foco do `dialog` (já há `role="dialog"`, falta *focus trap* e retorno de foco), rótulos dos botões só-ícone.

**LGPD / produto**
10. O app trata dados de saúde (sono, dor, FC, peso), vídeos e comprovantes de pagamento: faltam política de privacidade, termo de consentimento no cadastro, rotina de exclusão/exportação de dados do aluno e prazo de retenção dos vídeos.
11. Rate limiting/captcha no cadastro e no login (Supabase Auth → CAPTCHA/Turnstile), principalmente com o link público `?experiencia`.
12. Confirmar que o envio de e-mail usa SMTP próprio (o padrão do Supabase tem limite baixo e má entregabilidade) e que *redirect URLs* permitidas contêm apenas o domínio de produção.
13. Backups: habilitar PITR/backups automáticos do projeto (o projeto é novo e os backups manuais `bkp_*` indicam que não há rotina).

## Ordem de ação recomendada
1. **A1** (fechar o furo do comprovante) — imediato.
2. **A2** + **A5** (revogar execute, ativar senha vazada, MFA do treinador) — mesma semana.
3. **A3/A4** (cabeçalhos, pin + SRI) e **A8** (restringir colunas de `perfis`, revisar `registros`/`avaliacoes`).
4. Versionar migrações (melhoria 2) e criar testes de RLS antes de novas funcionalidades.
5. Limpeza (`bkp_*`, `search_path`) e demais melhorias.

> Limitações: não foi feito teste dinâmico/ofensivo contra produção, nem revisão linha-a-linha das ~2.300 linhas do front; as conclusões sobre XSS vêm de busca por padrões e amostragem. O corpo das funções `regra_avaliacao` e `novo_usuario` e a configuração de Auth (SMTP, redirect URLs, CAPTCHA) não foram inspecionados.
