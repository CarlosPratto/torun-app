# UP Recovery – página de venda + avaliação + agenda

- `index.html` – página de venda, serviços/preços e avaliação de 10 perguntas (pontuação → protocolo indicado)
- `agenda.html` – o cliente vê **só horários livres** e reserva. Não consegue desmarcar.
- `equipe.html` – login da equipe: cria horários, reserva para clientes, desmarca, exclui.
- `config.js` – marca, protocolos, preços, pacotes, perguntas e faixas de pontos (edite aqui)
- `api.js` – dados (modo demo no navegador ou Supabase)

## Colocar no ar (modo real)
1. Rodar `supabase/migrations/20261212000000_recover_agenda.sql` no Supabase (SQL Editor).
2. Criar o usuário de cada pessoa da equipe em Authentication → Users e cadastrar com o `insert` comentado no fim do SQL.
3. Em `config.js`: `modoDemo: false`, preencher `endereco` e conferir `duracaoPadrao`.
Acesso: `/recover/` (venda), `/recover/agenda.html`, `/recover/equipe.html`.
