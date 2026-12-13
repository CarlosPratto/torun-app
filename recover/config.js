// ============================================================
// UP Recovery – configuração central (marca, serviços, preços, avaliação).
// Fonte: artefatos "UP Recovery – Avaliação" e "UP Recovery – Caixa".
// Edite AQUI para mudar valores/textos; as páginas leem este arquivo.
// ============================================================
window.RECOVER_CONFIG = {
  nome: "UP Recovery",
  slogan: "Recovery esportivo para atletas",
  whatsapp: "5547988740659",
  endereco: "R. Alexandre Athanasio Gevaerd, 45 – Sala 3 – Centro 1, Brusque – SC, 88350-070 (anexo à Tutti Capelli)",
  mapsUrl: "https://maps.google.com/maps/place//data=!4m2!3m1!1s0x94df47de145fabc7:0xe0cd200a01cd1298?hl=pt",
  // true = agenda de demonstração (salva só no navegador). Mude para false depois de aplicar
  // a migração supabase/migrations/20261212000000_recover_agenda.sql no Supabase.
  modoDemo: false,
  supabaseUrl: "https://ukvzjjvljnlgsckdawzn.supabase.co",
  supabaseAnonKey: "sb_publishable_C2YjEBjGQsc9oMCwIXK7TA_tYdC_lQ2",
  duracaoPadrao: 50,   // cada horário dura 50 min; protocolos usam esse padrão e os avulsos (30 min) cabem nele

  // Comissão do colaborador (% sobre o valor pago): cliente que ele trouxe x cliente da clínica (veio à clínica, marcado pela gestão ou pelo site)
  comissao: { colaborador: 70, clinica: 50 },

  // Pacotes: desconto por quantidade de sessões
  pacotes: [{ sessoes: 4, desc: 10 }, { sessoes: 8, desc: 15 }, { sessoes: 12, desc: 20 }],

  // Protocolos: tabela oficial da clínica (indicação, benefícios, preço avulso). Plus e Full não têm faixa na pontuação.
  servicos: [
    { id: "electro-flow",    nome: "Electro Flow",    comp: "TENS + bota de compressão",                 preco: 117, indicacao: "Pós-treino, dor muscular e fadiga leve.",
      intro: "Seu corpo apresenta uma necessidade de recuperação leve, indicado um protocolo mais simples e objetivo.",
      beneficios: ["Alívio da dor", "Melhora da circulação", "Recuperação muscular rápida"] },
    { id: "fast-recovery",   nome: "Fast Recovery",   comp: "Sauna + bota de compressão",                preco: 100, indicacao: "Pernas pesadas, fadiga e recuperação pós-treino.",
      intro: "Suas respostas indicam fadiga leve e sensação de peso muscular; o foco é relaxamento e recuperação.",
      beneficios: ["Relaxamento muscular", "Redução do inchaço", "Melhora do retorno venoso"] },
    { id: "recovery-light",  nome: "Recovery Light",  comp: "Liberação miofascial + TENS",               preco: 130, indicacao: "Tensão muscular, dores localizadas e recuperação leve.",
      intro: "Suas respostas apontam para tensão e rigidez muscular, com necessidade de trabalhar a musculatura e melhorar a qualidade dos movimentos.",
      beneficios: ["Alívio da dor", "Relaxamento muscular", "Melhora da mobilidade"] },
    { id: "recovery-fly",    nome: "Recovery Fly",    comp: "Liberação miofascial + bota de compressão", preco: 120, indicacao: "Pós-treino intenso e recuperação entre competições.",
      intro: "Você apresenta uma necessidade maior de recuperação após esforço físico intenso.",
      beneficios: ["Redução de dores", "Menos inflamação", "Recuperação acelerada"] },
    { id: "recovery-plus",   nome: "Recovery Plus",   comp: "Sauna + liberação miofascial",              preco: 150, indicacao: "Rigidez muscular, estresse físico e sobrecarga.", intro: "", beneficios: ["Relaxamento profundo", "Melhora da flexibilidade", "Redução da tensão"] },
    { id: "recovery-power",  nome: "Recovery Power",  comp: "Sauna + TENS + bota de compressão",         preco: 170, indicacao: "Fadiga intensa, recuperação pós-treino e alto volume.",
      intro: "Sua pontuação indica um nível maior de fadiga e sobrecarga; interessante uma abordagem mais completa de recuperação.",
      beneficios: ["Alívio da dor", "Melhora da circulação", "Recuperação muscular completa"] },
    { id: "recovery-prime",  nome: "Recovery Prime",  comp: "Sauna + bota + liberação miofascial",       preco: 180, indicacao: "Pós-prova, sobrecarga muscular e recuperação avançada.",
      intro: "Suas respostas indicam uma necessidade elevada de recuperação, especialmente após provas ou períodos de treinamento intenso.",
      beneficios: ["Relaxamento profundo", "Diminuição de dores", "Recuperação completa"] },
    { id: "recovery-motion", nome: "Recovery Motion", comp: "Dry needling + liberação miofascial + bota", preco: 160, indicacao: "Dores musculares, pontos gatilho e restrição de movimentos.", avaliar: true,
      intro: "Indicado para dor localizada, pontos gatilho, restrição de movimento ou tensão muscular específica.",
      beneficios: ["Alívio profundo da dor", "Liberação de pontos gatilho", "Melhora da função muscular"] },
    { id: "recovery-max",    nome: "Recovery Max",    comp: "Dry needling + liberação miofascial + TENS", preco: 180, indicacao: "Dores persistentes, contraturas e recuperação intensiva.", avaliar: true,
      intro: "Indicado para sobrecarga muscular importante, contraturas, dores persistentes ou necessidade de recuperação mais intensa.",
      beneficios: ["Alívio da dor profunda", "Liberação de pontos gatilho", "Recuperação muscular avançada"] },
    { id: "full-recovery",   nome: "Full Recovery",   comp: "Sauna + bota + TENS + liberação miofascial", preco: 200, indicacao: "Recuperação completa, atletas de alto rendimento e pré/pós-competição.", intro: "", beneficios: ["Recuperação global", "Redução da inflamação", "Melhora da circulação", "Mais performance e prevenção de lesões"] }
  ],
  avulsos: [
    { id: "sauna",       nome: "Sauna",                  comp: "", preco: 50, duracao: 30 },
    { id: "bota",        nome: "Bota de compressão",     comp: "", preco: 60, duracao: 30 },
    { id: "tens",        nome: "TENS",                   comp: "", preco: 60, duracao: 30 },
    { id: "liberacao",   nome: "Liberação miofascial",   comp: "", preco: 150, duracao: 30 }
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
