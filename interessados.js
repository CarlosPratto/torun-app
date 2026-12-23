/* Tela "Interessados" (só treinador): funil, filtros, origem por colaborador e lista de promoção.
   vInteressados(el, api, ui)
   api.listar() | api.salvar(id, campos) | api.excluir(id) | api.convidar(id) -> código     ui: {openDlg, closeDlg, box, linkBase, demo} */
(function(){
"use strict";
const X=window.INSCRICAO_TEXTOS||{},PT=()=>X.pt;
const ST={novo:["Novo","pend"],conversa:["Em conversa",""],aluno:["Virou aluno","ok"],perdido:["Não fechou","miss"]};
const MOT=["Preço","Sem tempo","Não respondeu","Treina com outro treinador","Outro"];
const PRECO={Silver:89.9,Gold:120};
const IDI={pt:"Português",es:"Espanhol",en:"Inglês"};
const esc=s=>String(s==null?"":s).replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const brl=n=>n.toLocaleString("pt-BR",{style:"currency",currency:"BRL"});
const dia=d=>new Date(d).toLocaleDateString("pt-BR",{day:"2-digit",month:"2-digit",year:"2-digit"});
const fone=w=>/^55\d{10,11}$/.test(w)?`+55 (${w.slice(2,4)}) ${w.slice(4,-4)}-${w.slice(-4)}`:"+"+w;
const cel=s=>{s=String(s==null?"":s);if(/^[=+\-@\t\r]/.test(s))s="'"+s;return '"'+s.replace(/"/g,'""')+'"'};
/* mensagem no idioma da pessoa + tradução para o treinador */
const MSG={
 pt:n=>[`Oi, ${n}! Aqui é o Carlos, da To Run RP10s. Recebi o seu formulário, obrigado! Me conta: você já tem alguma prova em vista?`,""],
 es:n=>[`¡Hola, ${n}! Soy Carlos, de To Run RP10s. Recibí tu formulario, ¡gracias! Cuéntame: ¿ya tienes alguna carrera en mente?`,`Oi, ${n}! Sou o Carlos, da To Run RP10s. Recebi o seu formulário, obrigado! Me conta: já tem alguma corrida em mente?`],
 en:n=>[`Hi, ${n}! This is Carlos, from To Run RP10s. I got your form, thank you! Tell me: do you already have a race in mind?`,`Oi, ${n}! Aqui é o Carlos, da To Run RP10s. Recebi o seu formulário, obrigado! Me conta: você já tem uma prova em mente?`]};
const CONV={
 pt:(n,u)=>[`${n}, seja bem-vindo à To Run RP10s! Crie a sua conta no app por este link: ${u}\nSeu nome, marcas e dias de treino já vão preenchidos. Falta só o e-mail e a senha.`,""],
 es:(n,u)=>[`${n}, ¡bienvenido a To Run RP10s! Crea tu cuenta en la app con este enlace: ${u}\nTu nombre, tus marcas y tus días de entrenamiento ya están completos. Solo faltan el correo y la contraseña.`,`${n}, bem-vindo à To Run RP10s! Crie sua conta no app com este link. Seu nome, suas marcas e seus dias de treino já estão preenchidos. Só faltam o e-mail e a senha.`],
 en:(n,u)=>[`${n}, welcome to To Run RP10s! Create your account in the app with this link: ${u}\nYour name, personal bests and training days are already filled in. You only need to add your email and password.`,`${n}, bem-vindo à To Run RP10s! Crie sua conta no app com este link. Seu nome, recordes e dias de treino já estão preenchidos. Você só precisa colocar e-mail e senha.`]};
const QUER={Silver:"Silver",Gold:"Gold",duvida:"Ainda não sabe"};
const F={per:"0",st:"",obj:"",pla:"",idi:"",ori:"",promo:false,txt:""};
const origemDe=r=>r.colaborador?"c:"+r.colaborador:r.origem;
const origemTxt=k=>k.startsWith("c:")?"Colaborador: "+k.slice(2):PT().origem[k]||k;

window.vInteressados=async function(el,api,ui){
  let L=[];
  try{L=await api.listar()}catch(e){el.innerHTML=`<section class="card"><p class="muted">Não foi possível carregar os interessados. Toque em Atualizar.</p></section>`;return}
  const q=s=>el.querySelector(s);
  const noPer=()=>F.per==="0"?L:L.filter(r=>Date.now()-new Date(r.criado_em)<+F.per*864e5);
  const filtra=()=>noPer().filter(r=>(!F.st||r.status===F.st)&&(!F.obj||r.objetivo===F.obj)&&(!F.pla||r.plano_interesse===F.pla)&&(!F.idi||r.idioma===F.idi)&&(!F.ori||origemDe(r)===F.ori)&&(!F.promo||r.promo)&&
    (!F.txt||(r.nome+" "+r.whatsapp).toLowerCase().includes(F.txt.toLowerCase())));
  const cont=(a,s)=>a.filter(r=>r.status===s).length;
  function topo(){const P=noPer(),n=P.length,al=cont(P,"aluno"),max=Math.max(1,...Object.keys(ST).map(s=>cont(P,s)));
    const G={};P.forEach(r=>{const k=origemDe(r);(G[k]=G[k]||{n:0,a:0,c:0}).n++;if(r.status==="aluno"){G[k].a++;if(r.colaborador&&r.plano)G[k].c+=PRECO[r.plano]*.2}});
    const gs=Object.entries(G).sort((a,b)=>b[1].n-a[1].n);
    return `<section class="card"><h2>Funil</h2><div class="seg" id="iPer">${[["0","Tudo"],["30","30 dias"],["90","90 dias"]].map(([k,t])=>`<button data-p="${k}" aria-pressed="${F.per===k}">${t}</button>`).join("")}</div>
      <div class="kpis" style="margin-top:12px"><div class="kpi"><small>Preencheram</small><b>${n}</b></div><div class="kpi"><small>Viraram alunos</small><b>${al}</b></div><div class="kpi"><small>Conversão</small><b>${n?Math.round(al/n*100):0}%</b></div></div>
      <div class="iBars">${Object.entries(ST).map(([s,[t]])=>{const c=cont(P,s);return `<button class="iBar" data-st="${s}" aria-pressed="${F.st===s}"><span>${t}</span><span class="tr"><i style="width:${c/max*100}%"></i></span><b>${c}</b></button>`}).join("")}</div>
      <p class="muted" style="margin:8px 0 0">Toque numa linha para ver só essas pessoas.</p></section>
    <section class="card"><h2>De onde vieram</h2>${gs.length?`<table><thead><tr><th>Origem</th><th class="n">Pessoas</th><th class="n">Alunos</th><th class="n">20% da 1ª</th></tr></thead><tbody>${gs.map(([k,g])=>`<tr><td>${esc(origemTxt(k))}</td><td class="n">${g.n}</td><td class="n">${g.a}</td><td class="n">${g.c?brl(g.c):"–"}</td></tr>`).join("")}</tbody></table><p class="muted" style="margin:8px 0 0">Comissão do colaborador: 20% só da 1ª mensalidade de cada aluno que ele indicou.</p>`:`<p class="empty">Ninguém preencheu neste período.</p>`}
      <label for="iRef">Link próprio para um colaborador</label><div class="iLin"><input id="iRef" maxlength="40" placeholder="nome do colaborador"><button class="btn b2" id="iRefB">Copiar link</button></div><p class="msg" id="iRefM"></p></section>`}
  const opt=(id,rot,pares,val)=>`<div><label for="${id}">${rot}</label><select id="${id}"><option value="">Todos</option>${pares.map(([k,t])=>`<option value="${esc(k)}" ${val===k?"selected":""}>${esc(t)}</option>`).join("")}</select></div>`;
  function filtros(){const os=[...new Set(L.map(origemDe))].map(k=>[k,origemTxt(k)]);
    return `<section class="card"><h2>Pessoas</h2><input id="iTxt" type="search" placeholder="Buscar por nome ou número" aria-label="Buscar" value="${esc(F.txt)}">
      <div class="g2">${opt("iSt","Situação",Object.entries(ST).map(([k,a])=>[k,a[0]]),F.st)}${opt("iObj","Objetivo",Object.entries(PT().objetivo),F.obj)}${opt("iPla","Plano que quer",Object.entries(QUER),F.pla)}${opt("iIdi","Idioma",Object.entries(IDI),F.idi)}${opt("iOri","Origem",os,F.ori)}</div>
      <label class="chk"><input type="checkbox" id="iPro" ${F.promo?"checked":""}>Só quem aceitou promoções</label><div id="iLst"></div></section>
      <section class="card" id="iProm"></section>`}
  function lista(){const A=filtra(),ok=A.filter(r=>r.promo);
    q("#iLst").innerHTML=`<p class="muted" style="margin:14px 0 4px">${A.length} ${A.length===1?"pessoa":"pessoas"}</p>`+(A.length?A.map(r=>`<div class="iP"><div class="iH"><b>${esc(r.nome)}</b><span class="tag ${ST[r.status][1]}">${ST[r.status][0]}</span></div>
      <span class="muted">${esc(PT().objetivo[r.objetivo]||r.objetivo)} · ${esc(origemTxt(origemDe(r)))}${QUER[r.plano_interesse]?"<br>Plano que quer: <b>"+QUER[r.plano_interesse]+"</b>":""}<br>${dia(r.criado_em)} · ${esc(r.pais)}${r.etapa<2?" · parou no passo 1":""}${r.promo?" · aceita promoções":""}</span>
      <div class="btns" style="margin-top:8px"><button class="btn b1" data-z="${r.id}">WhatsApp</button><button class="btn b3" data-f="${r.id}">Ver e mudar</button>${r.status==="aluno"?`<button class="btn b2" data-c="${r.id}">Convidar para o app</button>`:""}</div></div>`).join(""):`<p class="empty">Nenhuma pessoa com esses filtros.</p>`);
    q("#iProm").innerHTML=`<h2>Lista para promoção</h2><p style="margin:0"><b>${ok.length}</b> ${ok.length===1?"pessoa":"pessoas"} dos filtros acima ${ok.length===1?"aceitou":"aceitaram"} receber promoções.</p>
      <p class="muted" style="margin:6px 0 0">Crie a lista de transmissão no WhatsApp com esses números. A mensagem só chega para quem tem o seu número salvo.</p>
      <div class="btns"><button class="btn b1" id="iCop" ${ok.length?"":"disabled"}>Copiar contatos</button>${ui.demo?"":`<button class="btn b3" id="iCsv" ${ok.length?"":"disabled"}>Baixar planilha</button>`}</div><p class="msg" id="iMsg"></p>`;
    q("#iLst").onclick=e=>{const b=e.target.closest("button");if(!b)return;const r=L.find(z=>z.id===(b.dataset.z||b.dataset.f||b.dataset.c));if(r)b.dataset.z?zap(r):b.dataset.c?convida(r,b):ficha(r)};
    q("#iCop").onclick=()=>copia(ok.map(r=>r.nome+"\t+"+r.whatsapp).join("\n"),q("#iMsg"),"Contatos copiados.");
    if(q("#iCsv"))q("#iCsv").onclick=()=>{const c="\ufeff"+[["Nome","WhatsApp","Idioma","País","Objetivo","Plano que quer","Situação","Origem"].map(cel).join(";")].concat(ok.map(r=>[r.nome,fone(r.whatsapp).replace("+",""),IDI[r.idioma],r.pais,PT().objetivo[r.objetivo],QUER[r.plano_interesse]||"",ST[r.status][0],origemTxt(origemDe(r))].map(cel).join(";"))).join("\r\n");
      const a=document.createElement("a");a.href=URL.createObjectURL(new Blob([c],{type:"text/csv;charset=utf-8"}));a.download="lista-promocao.csv";a.click();setTimeout(()=>URL.revokeObjectURL(a.href),4000)}}
  async function copia(t,m,okT){try{await navigator.clipboard.writeText(t);m.textContent=okT;m.className="msg"}catch(e){m.innerHTML=`Copie daqui:<textarea readonly>${esc(t)}</textarea>`}}
  async function convida(r,b){b.disabled=true;try{const c=await api.convidar(r.id);zap(r,(CONV[r.idioma]||CONV.pt)(r.nome.split(" ")[0],ui.appBase+"/?convite="+c))}catch(e){b.textContent="Não deu. Tente de novo"}b.disabled=false}
  function zap(r,pronta){const n=r.nome.split(" ")[0],[t,tr]=pronta||(MSG[r.idioma]||MSG.pt)(n);
    ui.box.innerHTML=`<h2>Falar com ${esc(n)}</h2><label for="zT">Mensagem${r.idioma!=="pt"?" em "+IDI[r.idioma].toLowerCase():""}</label><textarea id="zT">${esc(t)}</textarea>${tr?`<p class="muted"><b>Tradução:</b> ${esc(tr)}</p>`:""}
      <div class="btns"><a class="btn b1" id="zA" target="_blank" rel="noopener">Abrir o WhatsApp</a><button class="btn b3" id="zX">Fechar</button></div>${r.status==="novo"?`<p class="muted">Ao abrir, a situação passa para "Em conversa".</p>`:""}`;
    const A=ui.box.querySelector("#zA"),T=ui.box.querySelector("#zT"),h=()=>{A.href=`https://wa.me/${r.whatsapp}?text=${encodeURIComponent(T.value)}`};h();T.oninput=h;
    ui.box.querySelector("#zX").onclick=ui.closeDlg;
    A.onclick=async e=>{if(ui.demo)e.preventDefault();if(r.status==="novo"){try{await api.salvar(r.id,{status:"conversa"});r.status="conversa"}catch(z){}}ui.closeDlg();draw()};ui.openDlg();ui.box.scrollTop=0}
  function ficha(r){const f=r.ficha||null,x=PT(),li=(k,t)=>t?`<tr><td class="muted">${k}</td><td>${esc(t)}</td></tr>`:"";
    const nas=f&&/^\d{4}-\d\d-\d\d$/.test(f.nascimento||"")?f.nascimento.split("-").reverse().join("/"):"";
    ui.box.innerHTML=`<h2>${esc(r.nome)}</h2><p class="muted" style="margin:0">${esc(fone(r.whatsapp))} · ${esc(IDI[r.idioma])}${QUER[r.plano_interesse]?"<br>Plano que quer: <b>"+QUER[r.plano_interesse]+"</b>":""}</p>
      <label for="fS">Situação</label><select id="fS">${Object.entries(ST).map(([k,a])=>`<option value="${k}" ${r.status===k?"selected":""}>${a[0]}</option>`).join("")}</select>
      <div id="fA"><label for="fPl">Plano</label><select id="fPl"><option value="">Escolha</option>${Object.keys(PRECO).map(p=>`<option ${(r.plano||r.plano_interesse)===p?"selected":""}>${p}</option>`).join("")}</select></div>
      <div id="fN"><label for="fM">Por que não fechou?</label><select id="fM"><option value="">Escolha</option>${MOT.map(p=>`<option ${r.motivo===p?"selected":""}>${p}</option>`).join("")}</select></div>
      <label for="fO">Anotações</label><textarea id="fO" maxlength="1000">${esc(r.obs||"")}</textarea>
      <label class="chk"><input type="checkbox" id="fP" ${r.promo?"checked":""} ${r.promo?"":"disabled"}>Aceita promoções</label><p class="muted" style="margin:4px 0 0">${r.promo?"Desmarque se a pessoa pedir para sair.":"Só a própria pessoa pode aceitar, pelo formulário."}</p>
      <h3 style="margin-top:18px">Ficha de treino</h3>${f?`<table><tbody>${li("Nascimento",nas)}${li("Responsável",f.responsavel)}${li("Corre há",x.tempo[f.tempo])}${li("Marcas",Object.entries(f.marcas||{}).map(([k,m])=>(x.prova[k]||k)+": "+m).join(", "))}${li("Dias",(f.dias||[]).map(d=>x.dia[d]).join(", "))}${li("Horários",(f.horarios||[]).map(h=>x.horario[h]).join(", "))}${li("Onde treina",(f.locais||[]).map(h=>x.local[h]).join(", "))}${li("Dor ou lesão",f.lesao||"Não informou")}</tbody></table>`:`<p class="muted">Parou no passo 1. Você tem só o contato.</p>`}
      <p class="msg err" id="fE"></p><div class="btns"><button class="btn b1" id="fG">Salvar</button><button class="btn b3" id="fX">Fechar</button><button class="btn bd" id="fD">Excluir dados</button></div>`;
    const b=s=>ui.box.querySelector(s),v=()=>{b("#fA").hidden=b("#fS").value!=="aluno";b("#fN").hidden=b("#fS").value!=="perdido"};v();b("#fS").onchange=v;b("#fX").onclick=ui.closeDlg;
    b("#fG").onclick=async()=>{const s=b("#fS").value;if(s==="aluno"&&!b("#fPl").value){b("#fE").textContent="Escolha o plano.";return}
      const h=new Date(),hj=`${h.getFullYear()}-${String(h.getMonth()+1).padStart(2,"0")}-${String(h.getDate()).padStart(2,"0")}`;
      const c={status:s,plano:s==="aluno"?b("#fPl").value:null,motivo:s==="perdido"?b("#fM").value||null:null,virou_em:s==="aluno"?r.virou_em||hj:null,obs:b("#fO").value.trim()||null,promo:r.promo&&b("#fP").checked};
      try{await api.salvar(r.id,c);Object.assign(r,c);ui.closeDlg();draw()}catch(e){b("#fE").textContent="Não foi possível salvar. Tente de novo."}};
    let certeza=false;b("#fD").onclick=async()=>{if(!certeza){certeza=true;b("#fD").textContent="Confirmar exclusão";b("#fE").textContent="Isto apaga os dados desta pessoa e não dá para desfazer.";return}
      try{await api.excluir(r.id);L=L.filter(z=>z.id!==r.id);ui.closeDlg();draw()}catch(e){b("#fE").textContent="Não foi possível excluir. Tente de novo."}};
    ui.openDlg();ui.box.scrollTop=0}
  function draw(){el.innerHTML=(ui.antes||"")+topo()+filtros();lista();if(ui.depois)ui.depois();
    q("#iPer").onclick=e=>{const b=e.target.closest("button");if(b){F.per=b.dataset.p;draw()}};
    el.querySelectorAll(".iBar").forEach(b=>b.onclick=()=>{F.st=F.st===b.dataset.st?"":b.dataset.st;draw()});
    q("#iTxt").oninput=e=>{F.txt=e.target.value;lista()};
    [["#iSt","st"],["#iObj","obj"],["#iPla","pla"],["#iIdi","idi"],["#iOri","ori"]].forEach(([s,k])=>q(s).onchange=e=>{F[k]=e.target.value;if(k==="st")draw();else lista()});
    q("#iPro").onchange=e=>{F.promo=e.target.checked;lista()};
    q("#iRefB").onclick=()=>{const c=q("#iRef").value.normalize("NFD").replace(/[\u0300-\u036f]/g,"").toLowerCase().trim().replace(/\s+/g,"-").replace(/[^a-z0-9_-]/g,"").slice(0,40),m=q("#iRefM");
      if(!c){m.textContent="Escreva o nome do colaborador.";m.className="msg err";return}const u=ui.linkBase+"?ref="+c;copia(u,m,"Copiado: "+u)}}
  draw();
};
window.INTERESSADOS_CSS=`.iBars{margin-top:14px}.iBar{display:grid;grid-template-columns:104px minmax(0,1fr) 34px;gap:10px;align-items:center;width:100%;min-height:44px;padding:4px 8px;border:1.5px solid transparent;border-radius:12px;background:none;color:var(--tx);font:500 14px Poppins,system-ui,sans-serif;cursor:pointer;text-align:left}.iBar[aria-pressed=true]{border-color:var(--roxo);background:var(--bg)}.iBar .tr{height:18px;border-radius:6px;background:var(--bg);overflow:hidden}.iBar i{display:block;height:100%;background:var(--roxo);border-radius:6px}.iBar[data-st=aluno] i{background:var(--verde)}.iBar b{text-align:right}.iLin{display:grid;grid-template-columns:minmax(0,1fr) auto;gap:8px}.iP{padding:14px 0;border-top:1px solid var(--ln)}.iH{display:flex;justify-content:space-between;gap:10px;align-items:flex-start}.btn[disabled]{opacity:.45;cursor:default}`;
})();
