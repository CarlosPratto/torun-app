// ============================================================
// UP Recovery – configuração central (marca, serviços, preços, avaliação).
// Fonte: artefatos "UP Recovery – Avaliação" e "UP Recovery – Caixa".
// Edite AQUI para mudar valores/textos; as páginas leem este arquivo.
// ============================================================
window.RECOVER_CONFIG = {
  nome: "UP Recovery",
  slogan: "Recovery esportivo para atletas",
  whatsapp: "5547988740659",
  endereco: "Endereço da clínica – Cidade/UF",   // ⚠️ preencher
  // true = agenda de demonstração (salva só no navegador). Mude para false depois de aplicar
  // a migração supabase/migrations/20261212000000_recover_agenda.sql no Supabase.
  modoDemo: true,
  supabaseUrl: "https://ukvzjjvljnlgsckdawzn.supabase.co",
  supabaseAnonKey: "sb_publishable_C2YjEBjGQsc9oMCwIXK7TA_tYdC_lQ2",
  duracaoPadrao: 60,   // ⚠️ minutos por sessão (confirmar); o horário livre precisa ter pelo menos isso

  // Pacotes: desconto por quantidade de sessões
  pacotes: [{ sessoes: 4, desc: 10 }, { sessoes: 8, desc: 15 }, { sessoes: 12, desc: 20 }],

  // Protocolos (documento "SERVIÇOS" + tabela do Caixa). Plus e Full não têm faixa própria na pontuação.
  servicos: [
    { id: "electro-flow",    nome: "Electro Flow",    comp: "TENS + bota de compressão",                 preco: 117, perfil: ["Recuperação leve", "Alívio da dor", "Manutenção"],
      intro: "Seu corpo apresenta uma necessidade de recuperação leve, indicado um protocolo mais simples e objetivo.",
      beneficios: ["Auxilia no alívio da dor e desconforto", "Promove sensação de pernas mais leves", "Auxilia na recuperação após o exercício", "Favorece o relaxamento muscular"] },
    { id: "fast-recovery",   nome: "Fast Recovery",   comp: "Sauna + bota de compressão",                preco: 100, perfil: ["Fadiga leve", "Pernas pesadas", "Relaxamento"],
      intro: "Suas respostas indicam fadiga leve e sensação de peso muscular; o foco é relaxamento e recuperação.",
      beneficios: ["Relaxamento", "Sensação de pernas mais leves", "Auxilia na recuperação pós-treino", "Favorece o conforto muscular"] },
    { id: "recovery-light",  nome: "Recovery Light",  comp: "Liberação miofascial + TENS",               preco: 130, perfil: ["Rigidez muscular", "Tensão", "Ganho de mobilidade"],
      intro: "Suas respostas apontam para tensão e rigidez muscular, com necessidade de trabalhar a musculatura e melhorar a qualidade dos movimentos.",
      beneficios: ["Auxilia na redução da tensão muscular", "Promove relaxamento", "Auxilia no alívio do desconforto", "Pode favorecer a mobilidade"] },
    { id: "recovery-fly",    nome: "Recovery Fly",    comp: "Liberação miofascial + bota de compressão", preco: 120, perfil: ["Pós-treino intenso", "Recuperação acelerada"],
      intro: "Você apresenta uma necessidade maior de recuperação após esforço físico intenso.",
      beneficios: ["Auxilia no relaxamento muscular", "Reduz a sensação de tensão e fadiga", "Promove sensação de recuperação", "Combina liberação muscular com compressão"] },
    { id: "recovery-plus",   nome: "Recovery Plus",   comp: "Sauna + liberação miofascial",              preco: 150, perfil: ["Tensão acumulada", "Relaxamento profundo"], intro: "", beneficios: [] },
    { id: "recovery-power",  nome: "Recovery Power",  comp: "Sauna + TENS + bota de compressão",         preco: 170, perfil: ["Grande fadiga", "Alto volume de treino"],
      intro: "Sua pontuação indica um nível maior de fadiga e sobrecarga; interessante uma abordagem mais completa de recuperação.",
      beneficios: ["Relaxamento", "Auxilia no alívio de desconfortos", "Sensação de recuperação muscular mais completa", "Experiência de recuperação mais abrangente"] },
    { id: "recovery-prime",  nome: "Recovery Prime",  comp: "Sauna + bota + liberação miofascial",       preco: 180, perfil: ["Recuperação completa", "Pós-prova"],
      intro: "Suas respostas indicam uma necessidade elevada de recuperação, especialmente após provas ou períodos de treinamento intenso.",
      beneficios: ["Relaxamento muscular", "Auxilia na redução da sensação de fadiga", "Promove sensação de pernas mais leves", "Combina três estratégias de recuperação em uma sessão"] },
    { id: "recovery-motion", nome: "Recovery Motion", comp: "Dry needling + liberação miofascial + bota", preco: 160, perfil: ["Dor localizada", "Pontos gatilho", "Restrição de movimento"], avaliar: true,
      intro: "Indicado para dor localizada, pontos gatilho, restrição de movimento ou tensão muscular específica.",
      beneficios: ["Auxilia no alívio de desconfortos localizados", "Trabalha pontos de tensão muscular", "Pode favorecer a mobilidade", "Promove recuperação muscular"] },
    { id: "recovery-max",    nome: "Recovery Max",    comp: "Dry needling + liberação miofascial + TENS", preco: 180, perfil: ["Sobrecarga importante", "Contraturas", "Dores persistentes"], avaliar: true,
      intro: "Indicado para sobrecarga muscular importante, contraturas, dores persistentes ou necessidade de recuperação mais intensa.",
      beneficios: ["Auxilia no alívio de desconfortos", "Trabalha pontos de tensão", "Promove relaxamento muscular", "Complementa a recuperação após esforço intenso"] },
    { id: "full-recovery",   nome: "Full Recovery",   comp: "Sauna + bota + TENS + liberação miofascial", preco: 200, perfil: ["Recuperação máxima", "Semana de carga alta"], intro: "", beneficios: [] }
  ],
  avulsos: [
    { id: "sauna",       nome: "Sauna",                  comp: "", preco: 50 },
    { id: "bota",        nome: "Bota de compressão",     comp: "", preco: 60 },
    { id: "tens",        nome: "TENS",                   comp: "", preco: 60 },
    { id: "liberacao",   nome: "Liberação miofascial",   comp: "", preco: 150 }
  ],

  // Avaliação (documento "Pontuação"): 10 perguntas, cada resposta soma pontos [texto, pontos]
  perguntas: [
    { t: "Qual a intensidade do seu último treino?", o: [["Leve", 0], ["Moderado", 2], ["Intenso", 4], ["Competição ou treino muito intenso", 6]] },
    { t: "Como você avalia sua dor muscular hoje?", o: [["Nenhuma", 0], ["Leve", 2], ["Moderada", 4], ["Forte", 6]] },
    { t: "Você sente pernas pesadas ou fadiga muscular?", o: [["Não", 0], ["Pouco", 2], ["Sim", 4], ["Muito", 6]] },
    { t: "Existe algum ponto específico de dor ou contratura?", o: [["Não", 0], ["Um ponto", 3], ["Vários pontos", 6]] },
    { t: "Como está sua mobilidade hoje?", o: [["Normal", 0], ["Um pouco limitada", 2], ["Bastante limitada", 4]] },
    { t: "Qual foi seu último treino?", o: [["Descanso", 0], ["Musculação", 2], ["Corrida até 10 km", 3], ["Longão ou ciclismo", 4], ["Competição", 5]] },
    { t: "Como está seu nível de cansaço?", o: [["Nenhum", 0], ["Leve", 2], ["Moderado", 4], ["Muito cansado", 6]] },
    { t: "Você tem prova ou treino importante nas próximas 48 horas?", o: [["Não", 0], ["Sim", 2]] },
    { t: "Você sente que sua recuperação está lenta?", o: [["Não", 0], ["Um pouco", 3], ["Sim", 5]] },
    { t: "Seu principal objetivo hoje é?", o: [["Relaxar", 1], ["Diminuir dores", 2], ["Recuperar a musculatura", 3], ["Melhorar o desempenho", 4], ["Tratar um ponto específico de dor", 5]] }
  ],
  // Faixas de pontos → protocolo. Acima de 50: "motion-max" (equipe define Motion ou Max na avaliação).
  faixas: [
    { min: 0,  max: 10, servico: "electro-flow" },
    { min: 11, max: 18, servico: "fast-recovery" },
    { min: 19, max: 26, servico: "recovery-light" },
    { min: 27, max: 34, servico: "recovery-fly" },
    { min: 35, max: 42, servico: "recovery-power" },
    { min: 43, max: 50, servico: "recovery-prime" },
    { min: 51, max: 999, servico: "motion-max" }
  ],
  avisoAvaliacao: "Seu resultado é uma indicação baseada nas respostas do questionário e serve como direcionamento inicial. Antes da sessão, nossa equipe realiza uma breve avaliação para confirmar o protocolo mais adequado para o seu momento."
};
