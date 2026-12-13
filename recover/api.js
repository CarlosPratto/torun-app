// Camada de dados da agenda. Dois modos:
//  - demo: salva no localStorage do navegador (só para testar o visual)
//  - supabase: banco real; o cliente só enxerga horários livres e só reserva (nunca desmarca)
(function () {
  var C = window.RECOVER_CONFIG, KEY = "recover_demo_v1", SB = null;
  var esc = function (s) { return String(s == null ? "" : s).replace(/[&<>"']/g, function (c) { return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" }[c]; }); };
  var digits = function (s) { return String(s || "").replace(/\D/g, ""); };

  function sb() {
    if (!SB) SB = window.supabase.createClient(C.supabaseUrl, C.supabaseAnonKey);
    return SB;
  }
  // ---------- DEMO ----------
  function demoLoad() {
    var raw = localStorage.getItem(KEY);
    if (raw) return JSON.parse(raw);
    var rows = [], now = new Date(), id = 1;
    for (var d = 0; d < 12; d++) {
      var day = new Date(now.getFullYear(), now.getMonth(), now.getDate() + d);
      if (day.getDay() === 0) continue;
      [9, 10, 11, 14, 15, 16, 17].forEach(function (h) {
        var t = new Date(day.getFullYear(), day.getMonth(), day.getDate(), h, 0);
        var booked = (d + h) % 5 === 0;
        rows.push({ id: "d" + id++, inicio: t.toISOString(), duracao_min: 60, status: booked ? "reservado" : "livre",
          cliente_nome: booked ? "Cliente exemplo" : null, cliente_whatsapp: booked ? "47999990000" : null,
          servico: booked ? "massagem" : null, reservado_por: booked ? "equipe" : null, obs: null });
      });
    }
    demoSave(rows); return rows;
  }
  function demoBlocks() { return JSON.parse(localStorage.getItem('recover_demo_block') || '[]'); }
  function demoSave(r) { localStorage.setItem(KEY, JSON.stringify(r)); }

  var api = {
    esc: esc, digits: digits, cfg: C,
    servico: function (id) { return C.servicos.concat(C.avulsos).filter(function (s) { return s.id === id; })[0]; },
    dur: function (s) { return s.duracao || C.duracaoPadrao; },
    brl: function (v) { return "R$ " + Number(v).toLocaleString("pt-BR", { minimumFractionDigits: 0, maximumFractionDigits: 2 }); },
    whats: function (msg, numero) { return "https://wa.me/" + (numero || C.whatsapp) + "?text=" + encodeURIComponent(msg); },
    // normaliza para DDI+DDD+número (só dígitos); devolve "" se inválido
    fone: function (s) { var d = digits(s); if (d.length === 10 || d.length === 11) d = "55" + d; return /^[0-9]{12,13}$/.test(d) ? d : ""; },

    // ----- cliente -----
    livres: async function (minDur, colabId) {
      var de = new Date(), ate = new Date(Date.now() + 45 * 864e5), rows;
      if (C.modoDemo) {
        var bl = demoBlocks().filter(function (b) { return b.colaborador_id === colabId; }).map(function (b) { return new Date(b.inicio).getTime(); });
        rows = demoLoad().filter(function (r) { return r.status === "livre" && new Date(r.inicio) > de && bl.indexOf(new Date(r.inicio).getTime()) < 0; });
      } else {
        var res = await sb().rpc("recover_horarios_livres", { p_de: de.toISOString(), p_ate: ate.toISOString(), p_colab: colabId || null });
        if (res.error) throw res.error; rows = res.data || [];
      }
      return rows.filter(function (r) { return r.duracao_min >= (minDur || 0); })
        .sort(function (a, b) { return new Date(a.inicio) - new Date(b.inicio); });
    },
    reservar: async function (id, d) {
      if (C.modoDemo) {
        var rows = demoLoad(), r = rows.filter(function (x) { return x.id === id; })[0];
        if (!r || r.status !== "livre") return false;
        var cs = JSON.parse(localStorage.getItem("recover_demo_colabs") || "[]"), c = cs.filter(function (x) { return x.id === d.colab; })[0];
        r.status = "reservado"; r.cliente_nome = d.nome; r.cliente_whatsapp = digits(d.whatsapp); r.servico = d.servico; r.reservado_por = "cliente"; r.atendente_id = c ? c.id : null; r.atendente = c ? c.nome : null;
        demoSave(rows); return true;
      }
      var res = await sb().rpc("recover_reservar", { p_id: id, p_nome: d.nome, p_whatsapp: d.whatsapp, p_servico: d.servico, p_triagem: d.triagem || null, p_colab: d.colab || null });
      if (res.error) {
        var m = res.error.message || "";
        if (m.indexOf("colaborador_indisponivel") > -1) throw new Error("Esse colaborador não está disponível nesse horário. Escolha outro horário.");
        if (m.indexOf("limite_reservas") > -1) throw new Error("Você já tem 2 sessões futuras agendadas. Fale com a clínica para mudar.");
        if (m.indexOf("whatsapp_invalido") > -1) throw new Error("WhatsApp inválido. Use DDD + número.");
        if (m.indexOf("nome_invalido") > -1) throw new Error("Informe seu nome.");
        throw res.error;
      }
      return res.data === true;
    },

    // ----- equipe -----
    sessao: async function () {
      if (C.modoDemo) return localStorage.getItem("recover_demo_staff") ? { demo: true } : null;
      var s = await sb().auth.getSession(); if (!s.data.session) return null;
      var q = await sb().from("recover_equipe").select("user_id").limit(1);
      return q.data && q.data.length ? s.data.session : null;
    },
    entrar: async function (email, senha) {
      if (C.modoDemo) { if (senha !== "demo") throw new Error("No modo demonstração a senha é: demo"); localStorage.setItem("recover_demo_staff", "1"); return; }
      var r = await sb().auth.signInWithPassword({ email: email, password: senha });
      if (r.error) throw new Error("E-mail ou senha incorretos.");
      if (!(await api.sessao())) { await sb().auth.signOut(); throw new Error("Este usuário não faz parte da equipe."); }
    },
    sair: async function () { if (C.modoDemo) localStorage.removeItem("recover_demo_staff"); else await sb().auth.signOut(); },
    listar: async function (de, ate) {
      if (C.modoDemo) return demoLoad().filter(function (r) { var t = new Date(r.inicio); return t >= de && t < ate; })
        .sort(function (a, b) { return new Date(a.inicio) - new Date(b.inicio); });
      var q = await sb().from("recover_horarios").select("*").gte("inicio", de.toISOString()).lt("inicio", ate.toISOString()).order("inicio").limit(1000);
      if (q.error) throw q.error; return q.data;
    },
    gerar: async function (inicios, dur) {   // inicios: array de Date
      if (C.modoDemo) {
        var rows = demoLoad(); inicios.forEach(function (t) { rows.push({ id: "d" + Date.now() + Math.random().toString(36).slice(2, 6), inicio: t.toISOString(), duracao_min: dur, status: "livre" }); });
        demoSave(rows); return;
      }
      var q = await sb().from("recover_horarios").insert(inicios.map(function (t) { return { inicio: t.toISOString(), duracao_min: dur }; }));
      if (q.error) throw q.error;
    },
    reservarEquipe: async function (id, d) {
      if (C.modoDemo) { var rows = demoLoad(), r = rows.filter(function (x) { return x.id === id; })[0];
        r.status = "reservado"; r.cliente_nome = d.nome; r.cliente_whatsapp = digits(d.whatsapp); r.servico = d.servico; r.reservado_por = "equipe"; r.colaborador = d.colaborador; r.atendente_id = d.atendente_id || null; r.atendente = d.atendente || null; r.origem = d.origem || 'clinica'; r.obs = d.obs || null; demoSave(rows); return; }
      var q = await sb().from("recover_horarios").update({ status: "reservado", cliente_nome: d.nome, cliente_whatsapp: digits(d.whatsapp), servico: d.servico, obs: d.obs || null, reservado_por: "equipe", colaborador: d.colaborador, atendente_id: d.atendente_id || null, atendente: d.atendente || null, origem: d.origem || 'clinica', reservado_em: new Date().toISOString() }).eq("id", id).eq("status", "livre");
      if (q.error) throw q.error;
    },
    desmarcar: async function (id) {      // libera o horário de novo
      if (C.modoDemo) { var rows = demoLoad(), r = rows.filter(function (x) { return x.id === id; })[0];
        r.status = "livre"; r.cliente_nome = r.cliente_whatsapp = r.servico = r.reservado_por = r.obs = r.colaborador = r.atendente = r.atendente_id = null; r.origem = 'clinica'; demoSave(rows); return; }
      var q = await sb().from("recover_horarios").update({ status: "livre", cliente_nome: null, cliente_whatsapp: null, servico: null, triagem: null, obs: null, reservado_por: null, colaborador: null, atendente_id: null, atendente: null, origem: 'clinica', reservado_em: null }).eq("id", id);
      if (q.error) throw q.error;
    },
    colaboradoresPublico: async function () {
      if (C.modoDemo) return JSON.parse(localStorage.getItem("recover_demo_colabs") || "[]");
      var q = await sb().rpc("recover_colaboradores_publico"); if (q.error) throw q.error; return q.data || [];
    },
    bloqueios: async function (de, ate) {
      if (C.modoDemo) return demoBlocks().filter(function (b) { var t = new Date(b.inicio); return t >= de && t < ate; });
      var q = await sb().from("recover_indisponibilidades").select("colaborador_id,inicio").gte("inicio", de.toISOString()).lt("inicio", ate.toISOString()).limit(5000);
      if (q.error) throw q.error; return q.data;
    },
    bloquear: async function (colabId, inicios) {
      if (!inicios.length) return;
      if (C.modoDemo) { var l = demoBlocks(), has = l.map(function (b) { return b.colaborador_id + "|" + new Date(b.inicio).getTime(); });
        inicios.forEach(function (t) { var k = colabId + "|" + t.getTime(); if (has.indexOf(k) < 0) l.push({ colaborador_id: colabId, inicio: t.toISOString() }); });
        localStorage.setItem("recover_demo_block", JSON.stringify(l)); return; }
      var q = await sb().from("recover_indisponibilidades").upsert(inicios.map(function (t) { return { colaborador_id: colabId, inicio: t.toISOString() }; }), { onConflict: "colaborador_id,inicio", ignoreDuplicates: true });
      if (q.error) throw q.error;
    },
    desbloquear: async function (colabId, inicios) {
      if (!inicios.length) return;
      if (C.modoDemo) { var ks = inicios.map(function (t) { return t.getTime(); });
        localStorage.setItem("recover_demo_block", JSON.stringify(demoBlocks().filter(function (b) { return !(b.colaborador_id === colabId && ks.indexOf(new Date(b.inicio).getTime()) > -1); }))); return; }
      var q = await sb().from("recover_indisponibilidades").delete().eq("colaborador_id", colabId).in("inicio", inicios.map(function (t) { return t.toISOString(); }));
      if (q.error) throw q.error;
    },
    colaboradores: async function () {
      if (C.modoDemo) return JSON.parse(localStorage.getItem("recover_demo_colabs") || "[]");
      var q = await sb().from("recover_colaboradores").select("id,nome,whatsapp").order("nome"); if (q.error) throw q.error; return q.data;
    },
    addColaborador: async function (nome, whats) {
      nome = String(nome || "").trim(); if (nome.length < 2) throw new Error("Digite o nome do colaborador.");
      var f = whats ? api.fone(whats) : ""; if (whats && !f) throw new Error("WhatsApp inválido. Use DDD + número.");
      if (C.modoDemo) { var l = JSON.parse(localStorage.getItem("recover_demo_colabs") || "[]"); l.push({ id: "c" + Date.now(), nome: nome, whatsapp: f || null }); localStorage.setItem("recover_demo_colabs", JSON.stringify(l)); return; }
      var q = await sb().from("recover_colaboradores").insert({ nome: nome, whatsapp: f || null });
      if (q.error) throw new Error(q.error.code === "23505" ? "Esse colaborador já está cadastrado." : q.error.message);
    },
    setWhatsColaborador: async function (id, whats) {
      var f = whats ? api.fone(whats) : ""; if (whats && !f) throw new Error("WhatsApp inválido. Use DDD + número.");
      if (C.modoDemo) { localStorage.setItem("recover_demo_colabs", JSON.stringify(JSON.parse(localStorage.getItem("recover_demo_colabs") || "[]").map(function (c) { if (c.id === id) c.whatsapp = f || null; return c; }))); return; }
      var q = await sb().from("recover_colaboradores").update({ whatsapp: f || null }).eq("id", id); if (q.error) throw q.error;
    },
    removerColaborador: async function (id) {
      if (C.modoDemo) { localStorage.setItem("recover_demo_colabs", JSON.stringify(JSON.parse(localStorage.getItem("recover_demo_colabs") || "[]").filter(function (c) { return c.id !== id; }))); return; }
      var q = await sb().from("recover_colaboradores").delete().eq("id", id); if (q.error) throw q.error;
    },
    excluir: async function (id) {
      if (C.modoDemo) { demoSave(demoLoad().filter(function (x) { return x.id !== id; })); return; }
      var q = await sb().from("recover_horarios").delete().eq("id", id).eq("status", "livre"); if (q.error) throw q.error;
    }
  };
  window.RecoverAPI = api;
})();
