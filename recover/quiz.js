// Avaliação de 10 perguntas (pontuação -> protocolo indicado). Usada na página de venda e na agenda.
// RecoverQuiz.mount(elemento, { onPick: function (idDoServico) {...} })
(function () {
  var A = window.RecoverAPI, C = A.cfg, e = A.esc;
  window.RecoverQuiz = {
    mount: function (root, opts) {
      opts = opts || {}; opts.onPick = opts.onPick || function (id) { location.href = "agenda.html?servico=" + encodeURIComponent(id); };
      var $ = function (s) { return root.querySelector(s); };
      // ----- avaliação -----
      var Q = C.perguntas, ans = Q.map(function () { return null; }), dados = { nome: "", esporte: "", whatsapp: "" }, step = 0; // step 0 = dados
      var total = function () { return ans.reduce(function (s, a, i) { return s + (a == null ? 0 : Q[i].o[a][1]); }, 0); };
      var faixa = function (t) { return C.faixas.filter(function (f) { return t >= f.min && t <= f.max; })[0]; };

      function render() {
        var q = root, n = ans.filter(function (a) { return a != null; }).length;
        var h = '<div class="prog"><i style="width:' + (step / (Q.length + 1) * 100) + '%"></i></div><div class="pt">' + (step === 0 ? "Seus dados" : "Pergunta " + step + " de " + Q.length) + "</div>";
        if (step === 0) {
          h += '<h3>Para começar</h3><label for="d-nome">Nome completo</label><input type="text" id="d-nome" autocomplete="name" value="' + e(dados.nome) + '">' +
            '<label for="d-esp">Esporte ou prática principal</label><input type="text" id="d-esp" placeholder="Ex.: corrida de rua" value="' + e(dados.esporte) + '">' +
            '<label for="d-w">WhatsApp (com DDD)</label><input type="tel" id="d-w" autocomplete="tel" value="' + e(dados.whatsapp) + '">' +
            '<div class="nav2"><span></span><button class="btn" id="prox">Começar</button></div>';
        } else {
          var p = Q[step - 1];
          h += "<h3>" + e(p.t) + '</h3><div class="opts">' + p.o.map(function (o, j) { return '<button class="opt' + (ans[step - 1] === j ? " on" : "") + '" data-j="' + j + '">' + e(o[0]) + "</button>"; }).join("") + "</div>" +
            '<div class="nav2"><button class="btn sec" id="voltar">Voltar</button><button class="btn" id="prox">' + (step === Q.length ? "Ver minha indicação" : "Continuar") + "</button></div>";
        }
        q.innerHTML = h;
        var prox = $("#prox");
        if (step === 0) {
          var chk = function () { dados.nome = $("#d-nome").value; dados.esporte = $("#d-esp").value; dados.whatsapp = $("#d-w").value; prox.disabled = dados.nome.trim().length < 2 || A.digits(dados.whatsapp).length < 10; };
          ["#d-nome", "#d-esp", "#d-w"].forEach(function (s) { $(s).oninput = chk; }); chk();
        } else {
          prox.disabled = ans[step - 1] == null;
          q.querySelectorAll(".opt").forEach(function (b) { b.onclick = function () { ans[step - 1] = +b.dataset.j; render(); }; });
          $("#voltar").onclick = function () { step--; render(); };
        }
        prox.onclick = function () { if (step < Q.length) { step++; render(); } else resultado(); };
      }

      function precosPacote(s) {
        return C.pacotes.map(function (p) { return "<li><b>" + p.sessoes + "×</b> " + A.brl(Math.round(s.preco * p.sessoes * (1 - p.desc / 100))) + " (−" + p.desc + "%)</li>"; }).join("");
      }
      function cardSvc(s) {
        return '<div style="flex:1 1 240px"><h2>' + e(s.nome) + '</h2><div class="comp">' + e(s.comp) + '</div><div class="price">' + A.brl(s.preco) + ' <small>por sessão</small></div></div>';
      }
      function bloco(s) {
        return (s.intro ? '<p style="margin-top:14px">' + e(s.intro) + "</p>" : "") +
          '<p class="mut" style="margin:10px 0 0"><b>Indicação:</b> ' + e(s.indicacao) + "</p>" +
          (s.beneficios.length ? '<ul style="margin:14px 0 0;padding-left:18px;color:#d9e4c8">' + s.beneficios.map(function (x) { return "<li>" + e(x) + "</li>"; }).join("") + "</ul>" : "");
      }
      function resultado() {
        var t = total(), f = faixa(t), q = root, dupla = f.servico === "motion-max";
        var s = dupla ? null : A.servico(f.servico);
        var respostas = Q.map(function (p, i) { return p.t + " " + p.o[ans[i]][0]; });
        sessionStorage.setItem("recover_triagem", JSON.stringify({ nome: dados.nome.trim(), whatsapp: A.digits(dados.whatsapp), esporte: dados.esporte.trim(), pontos: t, respostas: respostas, indicado: dupla ? "recovery-motion" : f.servico }));
        var html = '<div class="res"><div class="row"><div class="score"><div><span class="big">' + t + "</span><small>pontos</small></div></div>";
        if (!dupla) {
          html += cardSvc(s) + "</div>" + bloco(s) +
            '<p class="pk" style="margin-top:14px"><b>Pacotes com desconto</b> – quanto mais sessões, maior o desconto:</p><ul class="chips" style="margin-top:0">' + precosPacote(s) + "</ul>" +
            '<div style="margin-top:18px;display:flex;gap:10px;flex-wrap:wrap"><button class="btn" data-pick="' + e(s.id) + '">Agendar meu horário</button><button class="btn sec" id="nv" style="color:#eef3e6;border-color:#3a4630">Refazer avaliação</button></div>';
        } else {
          var m = A.servico("recovery-motion"), x = A.servico("recovery-max");
          html += '<div style="flex:1 1 240px"><div class="mut">Indicação para ' + e(dados.nome.trim().split(" ")[0]) + '</div><h2>Motion ou Max</h2><div class="comp">A equipe define na avaliação, conforme sua dor</div></div></div>' +
            '<div class="grid" style="margin-top:16px">' + [m, x].map(function (v) {
              return '<div style="border:1px solid #2a3322;border-radius:12px;padding:16px"><h3 style="color:#fff">' + e(v.nome) + '</h3><div class="comp">' + e(v.comp) + "</div>" + bloco(v) +
                '<div class="price">' + A.brl(v.preco) + '</div><button class="btn sm" style="margin-top:10px" data-pick="' + e(v.id) + '">Agendar</button></div>'; }).join("") + "</div>" +
            '<div style="margin-top:18px"><button class="btn sec" id="nv" style="color:#eef3e6;border-color:#3a4630">Refazer avaliação</button></div>';
        }
        html += '<p class="note" style="margin-top:14px">' + e(C.avisoAvaliacao) + ' Dúvidas? <a style="color:var(--lime)" href="' + A.whats("Olá! Fiz a avaliação no site (" + t + " pontos) e quero tirar uma dúvida.") + '">WhatsApp</a>.</p></div>';
        q.innerHTML = '<div class="prog"><i style="width:100%"></i></div>' + html;
        q.querySelectorAll("[data-pick]").forEach(function (b) { b.onclick = function () { opts.onPick(b.dataset.pick); }; });
        $("#nv").onclick = function () { ans = Q.map(function () { return null; }); step = 0; render(); };
        q.scrollIntoView({ behavior: "smooth" });
      }
      render();
    }
  };
})();
