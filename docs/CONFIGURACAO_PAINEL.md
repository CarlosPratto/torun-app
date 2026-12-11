# Configuração no painel Supabase (itens que só o dono faz)

Projeto: `ukvzjjvljnlgsckdawzn`. Estado verificado em 2026-12-11 via `get_advisors` (security) e consulta a `storage.buckets` (somente leitura).

> Os caminhos de menu abaixo seguem o painel atual (supabase.com/dashboard/project/ukvzjjvljnlgsckdawzn). O Supabase muda rótulos com frequência; se algo não estiver onde indicado, use a busca do painel (Ctrl+K) pelo nome da opção.

## Estado atual (advisors de segurança)

| Item | Nível | Situação |
|---|---|---|
| `auth_leaked_password_protection` | WARN | Desativado (corrigir: item 1) |
| `function_search_path_mutable` (`_lbl`, `_r`, `_bloco_km`, `_bloco_seg`, `_adaptar_bloco`) | WARN | Pendente (corrigir via migration, não é painel) |
| `anon_security_definer_function_executable` (8 funções) | WARN | Pendente (migration: revogar EXECUTE de anon onde não for necessário; `iniciar_experiencia` pode ser intencional por causa do link `?experiencia`) |
| `authenticated_security_definer_function_executable` (9 funções) | WARN | Pendente (migration; revisar caso a caso) |
| `rls_enabled_no_policy` nas 3 tabelas `bkp_*_20261210` | INFO | Esperado (RLS sem policy = ninguém acessa via API); some ao dropar as tabelas |

Buckets (`storage.buckets`):

| Bucket | Público | Limite | MIMEs permitidos hoje |
|---|---|---|---|
| `comprovantes` | não | 10 MB | jpeg, png, heic, heif, webp, pdf (ok) |
| `avaliacoes` | não | 50 MB | `video/*`, `image/*`, `audio/*`, `application/pdf` (curingas: inclui svg; corrigir: item 4) |

---

## 1. Leaked password protection

- [ ] Painel: **Authentication** > **Sign In / Providers** (ou **Attack Protection**, conforme a versão) > **Password security** (ou **Providers > Email > Password**) > ativar **Prevent use of leaked passwords**.
- Valor: ligado. (Pode exigir plano Pro; se a opção estiver bloqueada, é limitação do plano.)
- Verificar: rodar `get_advisors` (security) e conferir que `auth_leaked_password_protection` sumiu; ou tentar cadastrar a senha `password123` e ver rejeição.

## 2. Mínimo de senha = 10

- [ ] Painel: **Authentication** > **Sign In / Providers** > **Email** (ou **Password security**) > **Minimum password length** = `10`.
- Opcional: **Password requirements** = letras minúsculas, maiúsculas e dígitos.
- Verificar: tentar criar usuário com 8 caracteres e ver erro `weak_password`. Conferir também se o `index.html` tem validação de tamanho no cliente; se tiver `minlength` menor que 10, ajustar o texto (fora do escopo deste documento).

## 3. MFA (TOTP) na conta do treinador

- [ ] Painel (projeto): **Authentication** > **Sign In / Providers** > **Multi-Factor** (ou **Authentication > MFA**) > **TOTP (App Authenticator)**: Enroll = Enabled, Verify = Enabled.
- [ ] A conta do treinador precisa cadastrar o fator. O painel não faz isso pelo usuário do app; é feito pelo app (`supabase.auth.mfa.enroll`) ou, se o app ainda não tiver tela de MFA, a recomendação é proteger a conta do **dono no painel Supabase**: **Account** (avatar) > **Account preferences / Security** > **Two-factor authentication** (ativar com app autenticador e guardar os códigos de recuperação).
- Verificar: no app, login do treinador pede o código de 6 dígitos; em `auth.mfa_factors` deve existir um fator `verified` para o usuário treinador.
- Atenção: só exigir AAL2 nas policies depois de a tela de MFA existir no app, senão o treinador fica trancado fora.

## 4. Bucket `avaliacoes`: MIMEs explícitos e limite de tamanho

- [ ] Painel: **Storage** > **Files** (buckets) > bucket `avaliacoes` > menu `...` > **Edit bucket**.
  - **Restrict file upload size** (Restrict file size): ligar e definir, por exemplo, `50 MB` (valor atual) ou menos se os vídeos forem curtos (recomendado 30 a 50 MB).
  - **Allowed MIME types**: substituir os curingas por lista explícita, sem `image/svg+xml`:
    `video/mp4, video/quicktime, video/webm, image/jpeg, image/png, image/webp, image/heic, image/heif, audio/mpeg, audio/mp4, audio/aac, audio/webm, audio/ogg, application/pdf`
  - Manter **Public bucket** desligado.
- Alternativa por SQL (precisa de aprovação, é escrita): `update storage.buckets set allowed_mime_types = array[...], file_size_limit = 52428800 where id = 'avaliacoes';`
- Verificar: `select allowed_mime_types, file_size_limit from storage.buckets where id='avaliacoes';` sem `*`; tentar subir um `.svg` e ver rejeição. Confirmar que o app não grava formatos fora da lista (ex.: gravação de áudio do navegador costuma ser `audio/webm`; vídeo do iPhone é `video/quicktime`).

## 5. Backups automáticos / PITR

- [ ] Painel: **Database** > **Backups**.
  - Aba **Scheduled backups**: planos Pro ou superior têm backup diário (7 dias de retenção no Pro). No plano Free não há backups restauráveis pelo painel.
  - Aba **Point in Time**: ativar o add-on PITR (pago, exige compute mínimo Small). Retenção recomendada: 7 dias.
- Valor recomendado: Pro com backup diário no mínimo; PITR se não puder perder mais de algumas horas de dados.
- Verificar: aparecer ao menos um backup listado com data recente; em PITR, a janela de restauração exibida.
- Complemento (independe do plano): `pg_dump` periódico (ver nota sobre `bkp_*` no relatório da Fase 4).

## 6. SMTP próprio

- [ ] Painel: **Authentication** > **Emails** > **SMTP Settings** (ou **Project Settings > Authentication > SMTP**) > **Enable custom SMTP**.
  - Sender email/name: endereço do domínio de produção (ex.: `nao-responda@seudominio.com.br`), nome "ToRun".
  - Host/porta/usuário/senha do provedor (Resend, Postmark, SES, Brevo...). Porta 465 (SSL) ou 587 (STARTTLS).
  - Configurar SPF, DKIM e DMARC no DNS do domínio.
- Depois: **Authentication** > **Rate Limits**: ajustar o limite de e-mails por hora (o padrão com SMTP próprio é baixo, 30/h).
- [ ] Revisar templates em **Authentication** > **Emails** > **Templates** (confirmação, recuperação de senha) em português.
- Verificar: disparar "Esqueci a senha" para uma conta de teste, o e-mail chega com o remetente do domínio próprio e não cai em spam.

## 7. Redirect URLs só com o domínio de produção

- [ ] Painel: **Authentication** > **URL Configuration**.
  - **Site URL**: `https://SEU-DOMINIO-DE-PRODUCAO`
  - **Redirect URLs**: apenas `https://SEU-DOMINIO-DE-PRODUCAO` e `https://SEU-DOMINIO-DE-PRODUCAO/**` se realmente necessário. Remover `localhost`, previews `*.vercel.app` e curingas amplos.
- Se usar previews da Vercel para testar login, adicionar temporariamente e remover depois.
- Verificar: o fluxo de recuperação de senha leva ao domínio de produção; um `redirect_to` de outro domínio é ignorado e cai no Site URL.

## 8. CAPTCHA (Cloudflare Turnstile) no Auth

- [ ] Criar o widget em dash.cloudflare.com > **Turnstile** > **Add widget** (modo **Managed**), hostname do domínio de produção. Copiar **Site key** e **Secret key**.
- [ ] Painel Supabase: **Authentication** > **Attack Protection** (ou **Bot and Abuse Protection**) > **Enable CAPTCHA protection** > provedor **Cloudflare Turnstile** > colar a **Secret key**.
- [ ] No front (`index.html`), carregar o widget com a Site key e enviar o token em `signInWithPassword`, `signUp`, `resetPasswordForEmail` via `options: { captchaToken }`. **Sem isso, ativar o CAPTCHA no painel quebra o login de todos.** Fazer o deploy do front antes de ligar no painel.
- Cuidado com o link público `?experiencia`: se ele usa login anônimo (`signInAnonymously`) ou chama `iniciar_experiencia` sem sessão, o CAPTCHA do Auth também vale para o login anônimo; o fluxo precisa obter e enviar o token do Turnstile também ali (widget invisível/managed), senão visitantes do link ficam bloqueados. Testar o link em janela anônima depois de ativar.
- Verificar: login/cadastro funcionam com o widget; chamada direta à API de auth sem `captchaToken` retorna `captcha verification process failed`.

---

## Ordem sugerida

1. Itens 1 e 2 (sem risco, sem mudança de código).
2. Item 4 (conferir formatos usados pelo app antes).
3. Item 7 e 6 (SMTP antes de depender do e-mail para recuperação).
4. Item 5 (plano/custo).
5. Itens 8 e 3 (exigem mudança no front; fazer deploy antes).
