# UP Recovery – página de venda + avaliação + agenda

- `index.html` – página única: avaliação (10 perguntas) ou escolha direta do procedimento, horário, dados e confirmação (`agenda.html` só redireciona para ela)
- `agenda.html` – o cliente vê **só horários livres** e reserva. Não consegue desmarcar.
- `equipe.html` – login da equipe: cria horários, reserva para clientes, desmarca, exclui.
- `config.js` – marca, protocolos, preços, pacotes, perguntas e faixas de pontos (edite aqui)
- `api.js` – dados (modo demo no navegador ou Supabase)

## Estado
- Migração `20261212000000_recover_agenda.sql` **já aplicada** no Supabase; `modoDemo: false`.
- Falta cadastrar a equipe: criar o usuário em Authentication → Users e rodar
  `insert into public.recover_equipe (user_id, nome) select id, 'Nome' from auth.users where email = 'email@exemplo.com';`
- Depois, entrar em `/recover/equipe.html` e criar os horários.
