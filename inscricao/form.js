/* Formulário de inscrição (público), em pt/es/en.
   mountInscricao(raiz, api, opcoes)
   api.iniciar(dados) -> token   |   api.completar(token, ficha) -> true
   Dias: 0 = segunda ... 6 = domingo, igual a perfis.dias_treino.
   Os valores gravados são códigos fixos; só o texto na tela muda de idioma. */
(function(){
"use strict";
const T={
pt:{h:"Vamos montar o seu treino",sub:"Responda e o Carlos fala com você pelo WhatsApp.",p1:"Passo 1 de 2: seu contato",p2:"Passo 2 de 2: seu treino",
 nome:"Nome completo",zap:"WhatsApp",pais:"País",outroPais:"Outro país",ddi:"Comece com o código do país, por exemplo +49",obj:"Qual é o seu objetivo?",ori:"Como você conheceu a consultoria?",pla:"Qual plano você quer?",plano:{Silver:"Silver",Gold:"Gold",duvida:"Ainda não sei"},
 promo:"Quero receber dicas e promoções pelo WhatsApp. (opcional, dá para sair quando quiser)",seguir:"Continuar",
 priv:"Usamos seus dados só para falar com você sobre a consultoria e montar o seu treino. Para corrigir ou apagar, é só pedir pelo WhatsApp.",
 nasc:"Data de nascimento",resp:"Nome do responsável",respA:"Você tem menos de 18 anos: um responsável precisa autorizar.",exp:"Há quanto tempo você corre?",marcas:"Suas melhores marcas",marcasA:"Se souber. Exemplo: 25:30 ou 1:52:10",
 dias:"Em quais dias você pode treinar?",hora:"Em quais horários?",les:"Você tem ou já teve dor ou lesão?",lesA:"Se não, deixe em branco.",onde:"Onde você pode treinar?",
 aut:"Autorizo o uso destas informações, inclusive as de saúde, para montar o meu treino.",enviar:"Enviar",voltar:"Voltar",enviando:"Enviando…",
 fimH:"Recebido!",fimP:"O Carlos vai falar com você pelo WhatsApp. Salve este número para receber as mensagens:",abrir:"Abrir o WhatsApp",salvar:"Salvar contato",
 msgZap:"Oi, Carlos! Sou {n} e acabei de preencher o formulário da To Run RP10s.",
 e:{nome:"Escreva o seu nome completo.",zap:"Confira o número do WhatsApp, com DDD.",obj:"Escolha um objetivo.",ori:"Escolha uma opção.",nasc:"Confira a data de nascimento.",resp:"Escreva o nome do responsável.",exp:"Escolha uma opção.",marca:"Use o formato 25:30 ou 1:52:10.",dias:"Marque pelo menos um dia.",aut:"Marque a autorização para enviar.",rede:"Não foi possível enviar. Confira a internet e tente de novo.",muitas:"Muitos envios agora. Tente de novo mais tarde ou chame no WhatsApp."},
 objetivo:{comecar:"Começar a correr",primeira:"Correr a primeira prova",melhorar:"Melhorar meu tempo em 5 ou 10 km",meia:"Meia maratona (21 km)",maratona:"Maratona (42 km)",outro:"Outro"},
 origem:{instagram:"Instagram",amigo:"Indicação de amigo",colaborador:"Colaborador da To Run",google:"Google",outro:"Outro"},
 tempo:{zero:"Ainda não corro",m6:"Menos de 6 meses",a1:"6 meses a 1 ano",a2:"1 a 2 anos",a5:"2 a 5 anos",mais:"Mais de 5 anos"},
 dia:["Seg","Ter","Qua","Qui","Sex","Sáb","Dom"],horario:{cedo:"Início da manhã",manha:"Fim da manhã",tarde:"Tarde",noite:"Noite",varia:"Varia"},
 local:{rua:"Rua",pista:"Pista",esteira:"Esteira",academia:"Academia",gramado:"Gramado",morro:"Morro",gps:"Tenho relógio com GPS"},prova:{k5:"5 km",k10:"10 km",k21:"21 km",k42:"42 km"}},
es:{h:"Vamos a armar tu entrenamiento",sub:"Responde y Carlos te escribe por WhatsApp.",p1:"Paso 1 de 2: tu contacto",p2:"Paso 2 de 2: tu entrenamiento",
 nome:"Nombre completo",zap:"WhatsApp",pais:"País",outroPais:"Otro país",ddi:"Empieza con el código del país, por ejemplo +49",obj:"¿Cuál es tu objetivo?",ori:"¿Cómo conociste la asesoría?",pla:"¿Qué plan quieres?",plano:{Silver:"Silver",Gold:"Gold",duvida:"Todavía no sé"},
 promo:"Quiero recibir consejos y promociones por WhatsApp. (opcional, puedes salir cuando quieras)",seguir:"Continuar",
 priv:"Usamos tus datos solo para hablar contigo sobre la asesoría y armar tu entrenamiento. Para corregirlos o borrarlos, pídelo por WhatsApp.",
 nasc:"Fecha de nacimiento",resp:"Nombre del responsable",respA:"Tienes menos de 18 años: un adulto responsable debe autorizar.",exp:"¿Hace cuánto corres?",marcas:"Tus mejores marcas",marcasA:"Si las sabes. Ejemplo: 25:30 o 1:52:10",
 dias:"¿Qué días puedes entrenar?",hora:"¿En qué horarios?",les:"¿Tienes o tuviste dolor o alguna lesión?",lesA:"Si no, déjalo en blanco.",onde:"¿Dónde puedes entrenar?",
 aut:"Autorizo el uso de esta información, incluida la de salud, para armar mi entrenamiento.",enviar:"Enviar",voltar:"Volver",enviando:"Enviando…",
 fimH:"¡Recibido!",fimP:"Carlos te va a escribir por WhatsApp. Guarda este número para recibir los mensajes:",abrir:"Abrir WhatsApp",salvar:"Guardar contacto",
 msgZap:"¡Hola, Carlos! Soy {n} y acabo de completar el formulario de To Run RP10s.",
 e:{nome:"Escribe tu nombre completo.",zap:"Revisa el número de WhatsApp.",obj:"Elige un objetivo.",ori:"Elige una opción.",nasc:"Revisa la fecha de nacimiento.",resp:"Escribe el nombre del responsable.",exp:"Elige una opción.",marca:"Usa el formato 25:30 o 1:52:10.",dias:"Marca al menos un día.",aut:"Marca la autorización para enviar.",rede:"No se pudo enviar. Revisa tu conexión e inténtalo de nuevo.",muitas:"Hay muchos envíos ahora. Inténtalo más tarde o escribe por WhatsApp."},
 objetivo:{comecar:"Empezar a correr",primeira:"Correr mi primera carrera",melhorar:"Mejorar mi tiempo en 5 o 10 km",meia:"Media maratón (21 km)",maratona:"Maratón (42 km)",outro:"Otro"},
 origem:{instagram:"Instagram",amigo:"Recomendación de un amigo",colaborador:"Colaborador de To Run",google:"Google",outro:"Otro"},
 tempo:{zero:"Todavía no corro",m6:"Menos de 6 meses",a1:"6 meses a 1 año",a2:"1 a 2 años",a5:"2 a 5 años",mais:"Más de 5 años"},
 dia:["Lun","Mar","Mié","Jue","Vie","Sáb","Dom"],horario:{cedo:"Temprano",manha:"Media mañana",tarde:"Tarde",noite:"Noche",varia:"Varía"},
 local:{rua:"Calle",pista:"Pista",esteira:"Cinta",academia:"Gimnasio",gramado:"Césped",morro:"Cuestas",gps:"Tengo reloj con GPS"},prova:{k5:"5 km",k10:"10 km",k21:"21 km",k42:"42 km"}},
en:{h:"Let's build your training plan",sub:"Answer and Carlos will message you on WhatsApp.",p1:"Step 1 of 2: your contact",p2:"Step 2 of 2: your training",
 nome:"Full name",zap:"WhatsApp",pais:"Country",outroPais:"Another country",ddi:"Start with your country code, for example +49",obj:"What is your goal?",ori:"How did you hear about the coaching?",pla:"Which plan do you want?",plano:{Silver:"Silver",Gold:"Gold",duvida:"Not sure yet"},
 promo:"I want to receive tips and offers on WhatsApp. (optional, leave anytime)",seguir:"Continue",
 priv:"We only use your data to talk to you about the coaching and build your plan. To correct or delete it, just ask on WhatsApp.",
 nasc:"Date of birth",resp:"Parent or guardian's name",respA:"You are under 18: a parent or guardian must authorize this.",exp:"How long have you been running?",marcas:"Your personal bests",marcasA:"If you know them. Example: 25:30 or 1:52:10",
 dias:"Which days can you train?",hora:"What times?",les:"Do you have, or have you had, any pain or injury?",lesA:"If not, leave it blank.",onde:"Where can you train?",
 aut:"I authorize the use of this information, including health information, to build my training plan.",enviar:"Send",voltar:"Back",enviando:"Sending…",
 fimH:"Got it!",fimP:"Carlos will message you on WhatsApp. Save this number so you receive his messages:",abrir:"Open WhatsApp",salvar:"Save contact",
 msgZap:"Hi, Carlos! I'm {n} and I just filled in the To Run RP10s form.",
 e:{nome:"Enter your full name.",zap:"Check your WhatsApp number.",obj:"Choose a goal.",ori:"Choose an option.",nasc:"Check your date of birth.",resp:"Enter the parent or guardian's name.",exp:"Choose an option.",marca:"Use the format 25:30 or 1:52:10.",dias:"Select at least one day.",aut:"Check the authorization to send.",rede:"Could not send. Check your connection and try again.",muitas:"Too many submissions right now. Try later or message us on WhatsApp."},
 objetivo:{comecar:"Start running",primeira:"Run my first race",melhorar:"Improve my 5 or 10 km time",meia:"Half marathon (21 km)",maratona:"Marathon (42 km)",outro:"Other"},
 origem:{instagram:"Instagram",amigo:"A friend",colaborador:"To Run partner",google:"Google",outro:"Other"},
 tempo:{zero:"I don't run yet",m6:"Less than 6 months",a1:"6 months to 1 year",a2:"1 to 2 years",a5:"2 to 5 years",mais:"More than 5 years"},
 dia:["Mon","Tue","Wed","Thu","Fri","Sat","Sun"],horario:{cedo:"Early morning",manha:"Late morning",tarde:"Afternoon",noite:"Evening",varia:"It varies"},
 local:{rua:"Road",pista:"Track",esteira:"Treadmill",academia:"Gym",gramado:"Grass",morro:"Hills",gps:"I have a GPS watch"},prova:{k5:"5 km",k10:"10 km",k21:"21 km",k42:"42 km"}}};
const PAISES=[["Brasil","55"],["Argentina","54"],["Uruguai","598","Uruguay"],["Paraguai","595","Paraguay"],["Chile","56"],["Peru","51","Perú"],["Colômbia","57","Colombia"],["México","52"],["Espanha","34","España","Spain"],["Portugal","351"],["Estados Unidos","1","Estados Unidos","United States"],["Outro",""]];
const esc=s=>String(s==null?"":s).replace(/[&<>"']/g,c=>({"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"}[c]));
const TEMPO=/^(?:(\d{1,2}):)?([0-5]?\d):([0-5]\d)$/;
function idade(d){const m=/^(\d{4})-(\d\d)-(\d\d)$/.exec(d||"");if(!m)return null;const h=new Date();let a=h.getFullYear()-m[1];if(h.getMonth()+1<+m[2]||(h.getMonth()+1===+m[2]&&h.getDate()<+m[3]))a--;return a}
function idiomaInicial(){try{const s=localStorage.getItem("torun_lang");if(T[s])return s}catch(e){}const n=(navigator.language||"pt").toLowerCase();return n.startsWith("es")?"es":n.startsWith("en")?"en":"pt"}

window.mountInscricao=function(raiz,api,op){
  op=op||{};
  let L=op.idioma||idiomaInicial(),passo=1,token=null,busy=false;
  const v={nome:"",pais:L==="pt"?0:L==="es"?1:10,zap:"",objetivo:"",plano:op.plano||"",origem:op.colaborador?"colaborador":"",promo:false,site:"",nasc:"",resp:"",tempo:"",m:{},dias:[],hora:[],les:"",onde:[],aut:false};
  const q=s=>raiz.querySelector(s);
  const t=()=>T[L];
  const ops=(nome,map,multi)=>`<div class="ops" role="group" aria-label="${esc(nome)}" data-ops="${nome}" ${multi?"data-multi":""}>${Object.entries(map).map(([k,x])=>{const on=multi?v[nome].includes(k):v[nome]===k;return `<button type="button" data-k="${k}" aria-pressed="${on}">${esc(x)}</button>`}).join("")}</div>`;
  const err=k=>`<p class="erro" id="e_${k}" role="alert"></p>`;
  const nomePais=p=>L==="es"&&p[2]?p[2]:L==="en"?(p[3]||(p[0]==="Brasil"?"Brazil":p[2]||p[0])):p[0];
  function etapa1(){const x=t(),out=!PAISES[v.pais][1];return `<section class="card">
    <label class="q" for="f_nome">${x.nome}</label><input id="f_nome" autocomplete="name" maxlength="80" value="${esc(v.nome)}">${err("nome")}
    <label class="q" for="f_zap">${x.zap}</label><div class="tel"><select id="f_pais" aria-label="${x.pais}">${PAISES.map((p,i)=>`<option value="${i}" ${i===+v.pais?"selected":""}>${p[1]?esc(nomePais(p))+" +"+p[1]:x.outroPais}</option>`).join("")}</select>
    <input id="f_zap" type="tel" inputmode="tel" autocomplete="tel-national" maxlength="22" value="${esc(v.zap)}"></div>${out?`<span class="aj">${x.ddi}</span>`:""}${err("zap")}
    <span class="q">${x.obj}</span>${ops("objetivo",x.objetivo)}${err("obj")}
    <span class="q">${x.pla}</span>${ops("plano",x.plano)}
    ${op.colaborador?"":`<span class="q">${x.ori}</span>${ops("origem",x.origem)}${err("ori")}`}
    <label class="aut"><input type="checkbox" id="f_promo" ${v.promo?"checked":""}><span>${x.promo}</span></label>
    <div class="hp" aria-hidden="true"><label>Site<input id="f_site" tabindex="-1" autocomplete="off"></label></div>
    <button class="btn b1 full" id="ir" style="margin-top:20px">${x.seguir}</button>${err("geral")}<p class="priv">${x.priv}</p></section>`}
  function etapa2(){const x=t(),i=idade(v.nasc),men=i!=null&&i>=0&&i<18;return `<section class="card">
    <label class="q" for="f_nasc">${x.nasc}</label><input id="f_nasc" type="date" value="${esc(v.nasc)}">${err("nasc")}
    <div id="men" ${men?"":"hidden"}><label class="q" for="f_resp">${x.resp}</label><span class="aj">${x.respA}</span><input id="f_resp" maxlength="80" value="${esc(v.resp)}">${err("resp")}</div>
    <span class="q">${x.exp}</span>${ops("tempo",x.tempo)}${err("exp")}
    <span class="q">${x.marcas}</span><span class="aj">${x.marcasA}</span><div class="mk5">${Object.entries(x.prova).map(([k,n])=>`<div><label for="f_${k}">${n}</label><input id="f_${k}" data-m="${k}" inputmode="text" maxlength="8" value="${esc(v.m[k]||"")}"></div>`).join("")}</div>${err("marca")}
    <span class="q">${x.dias}</span>${ops("dias",Object.fromEntries(x.dia.map((n,d)=>["d"+d,n])),true)}${err("dias")}
    <span class="q">${x.hora}</span>${ops("hora",x.horario,true)}
    <span class="q">${x.onde}</span>${ops("onde",x.local,true)}
    <label class="q" for="f_les">${x.les}</label><span class="aj">${x.lesA}</span><textarea id="f_les" maxlength="600">${esc(v.les)}</textarea>
    <label class="aut"><input type="checkbox" id="f_aut" ${v.aut?"checked":""}><span>${x.aut}</span></label>${err("aut")}
    <button class="btn b1 full" id="ir" style="margin-top:20px">${x.enviar}</button>${err("geral")}
    <button class="btn b3 full" id="volta" style="margin-top:8px">${x.voltar}</button></section>`}
  const zapN=op.whatsapp||"",zapF=zapN.replace(/^(\d\d)(\d\d)(\d{5})(\d{4})$/,"+$1 $2 $3-$4");
  function fim(){const x=t();return `<section class="card fim"><h2>${x.fimH}</h2><p>${x.fimP}</p><p class="num">${esc(zapF)}</p>
    <a class="btn b1 full" href="https://wa.me/${esc(zapN)}?text=${encodeURIComponent(x.msgZap.replace("{n}",v.nome.trim()))}" target="_blank" rel="noopener">${x.abrir}</a>
    ${op.demo?"":`<button class="btn b3 full" id="vcf">${x.salvar}</button>`}${op.demo?`<button class="btn b3 full" id="denovo">Preencher de novo</button>`:""}</section>`}
  function draw(topo){const x=t();document.documentElement.lang={pt:"pt-BR",es:"es",en:"en"}[L];
    raiz.innerHTML=`<header class="insTop"><div class="ins"><div class="lin"><div class="brand">To Run <em>RP10s</em></div><select id="f_lang" class="langsel" aria-label="Idioma / Language"><option value="pt">Português</option><option value="es">Español</option><option value="en">English</option></select></div>
      <h1>${passo===3?"To Run RP10s":x.h}</h1>${passo===3?"":`<p>${x.sub}</p><div class="passo"><i class="on"></i><i class="${passo>1?"on":""}"></i></div><small>${passo===1?x.p1:x.p2}</small>`}<div style="height:22px"></div></div></header>
      <div class="ins">${passo===1?etapa1():passo===2?etapa2():fim()}</div>`;
    q("#f_lang").value=L;bind();if(topo&&!op.demo)scrollTo(0,0);else if(topo)raiz.scrollIntoView({block:"start"})}
  function bind(){
    q("#f_lang").onchange=e=>{L=e.target.value;try{localStorage.setItem("torun_lang",L)}catch(z){}draw()};
    const liga=(id,k)=>{const e=q(id);if(e)e.oninput=()=>{v[k]=e.type==="checkbox"?e.checked:e.value}};
    [["#f_nome","nome"],["#f_zap","zap"],["#f_promo","promo"],["#f_site","site"],["#f_resp","resp"],["#f_les","les"],["#f_aut","aut"]].forEach(a=>liga(a[0],a[1]));
    if(q("#f_pais"))q("#f_pais").onchange=e=>{v.pais=+e.target.value;draw()};
    if(q("#f_nasc"))q("#f_nasc").onchange=e=>{v.nasc=e.target.value;const i=idade(v.nasc);q("#men").hidden=!(i!=null&&i>=0&&i<18)};
    raiz.querySelectorAll("[data-m]").forEach(e=>e.oninput=()=>{v.m[e.dataset.m]=e.value});
    raiz.querySelectorAll("[data-ops]").forEach(g=>g.onclick=e=>{const b=e.target.closest("button");if(!b)return;const n=g.dataset.ops,k=b.dataset.k;
      if("multi" in g.dataset){v[n]=v[n].includes(k)?v[n].filter(z=>z!==k):v[n].concat(k)}else v[n]=k;
      g.querySelectorAll("button").forEach(z=>z.setAttribute("aria-pressed","multi" in g.dataset?v[n].includes(z.dataset.k):v[n]===z.dataset.k))});
    const limpa=e=>{let n=e.target.closest(".ops,.tel,.mk5,.aut,input,select,textarea");if(!n)return;n=n.closest(".tel,.mk5,.aut")||n;while((n=n.nextElementSibling)&&!n.matches(".q,button"))if(n.matches(".erro")){n.textContent="";break}};
    const c=q(".ins>.card");c.addEventListener("input",limpa);c.addEventListener("click",e=>{if(e.target.closest(".ops button"))limpa(e)});
    if(q("#ir"))q("#ir").onclick=passo===1?envia1:envia2;
    if(q("#volta"))q("#volta").onclick=()=>{passo=1;draw(true)};
    if(q("#denovo"))q("#denovo").onclick=()=>window.mountInscricao(raiz,api,op);
    if(q("#vcf"))q("#vcf").onclick=()=>{const b=new Blob([`BEGIN:VCARD\r\nVERSION:3.0\r\nN:Pratto;Carlos;;;\r\nFN:Carlos Pratto - To Run RP10s\r\nTEL;TYPE=CELL:+${zapN}\r\nEND:VCARD\r\n`],{type:"text/vcard"}),a=document.createElement("a");a.href=URL.createObjectURL(b);a.download="to-run-rp10s.vcf";a.click();setTimeout(()=>URL.revokeObjectURL(a.href),4000)};
  }
  function erros(o){raiz.querySelectorAll(".erro").forEach(e=>e.textContent="");const ks=Object.keys(o);ks.forEach(k=>{const e=q("#e_"+k);if(e)e.textContent=o[k]});
    if(ks.length){const e=q("#e_"+ks[0]);if(e)e.scrollIntoView({block:"center",behavior:"smooth"})}return ks.length}
  function numero(){let d=v.zap.replace(/\D/g,"");const c=PAISES[v.pais][1];
    if(!c)return /^\s*(\+|00)/.test(v.zap)?(d=d.replace(/^00/,""),d.length>=8&&d.length<=15?d:null):null;
    if(d.startsWith(c)&&d.length>(c==="55"?11:10))d=d.slice(c.length);d=d.replace(/^0+/,"");
    if(c==="55")return /^[1-9]\d9\d{8}$/.test(d)||/^[1-9]\d[2-5]\d{7}$/.test(d)?c+d:null;
    return d.length>=7&&d.length<=11?c+d:null}
  async function manda(f){if(busy)return;busy=true;const b=q("#ir"),s=b.textContent;b.disabled=true;b.textContent=t().enviando;
    try{await f();draw(true)}catch(e){b.disabled=false;b.textContent=s;erros({geral:/muitas/.test(e&&e.message||"")?t().e.muitas:t().e.rede})}busy=false}
  function envia1(){const x=t().e,o={},n=numero();if(v.nome.trim().length<2)o.nome=x.nome;if(!n)o.zap=x.zap;if(!v.objetivo)o.obj=x.obj;if(!v.origem)o.ori=x.ori;if(erros(o))return;
    manda(async()=>{if(v.site){passo=3;return}
      token=await api.iniciar({idioma:L,nome:v.nome.trim(),whatsapp:n,pais:PAISES[v.pais][0],objetivo:v.objetivo,plano:v.plano,origem:v.origem,colaborador:op.colaborador||"",promo:v.promo});if(!token)throw new Error("rede");passo=2})}
  function envia2(){const x=t().e,o={},i=idade(v.nasc);if(i==null||i<5||i>100)o.nasc=x.nasc;else if(i<18&&v.resp.trim().length<2)o.resp=x.resp;if(!v.tempo)o.exp=x.exp;
    if(Object.values(v.m).some(z=>z.trim()&&!TEMPO.test(z.trim())))o.marca=x.marca;if(!v.dias.length)o.dias=x.dias;if(!v.aut)o.aut=x.aut;if(erros(o))return;
    const m={};Object.entries(v.m).forEach(([k,z])=>{if(z.trim())m[k]=z.trim()});
    manda(async()=>{const ok=await api.completar(token,{nascimento:v.nasc,responsavel:i<18?v.resp.trim():"",tempo:v.tempo,marcas:m,dias:v.dias.map(d=>+d.slice(1)).sort(),horarios:v.hora,locais:v.onde,lesao:v.les.trim()});if(!ok)throw new Error("rede");passo=3})}
  draw();
};
window.INSCRICAO_TEXTOS=T;
})();
