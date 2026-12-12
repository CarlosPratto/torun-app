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

  // Protocolos (tabela de serviços da clínica)
  servicos: [
    { id: "electro-flow",    nome: "Electro Flow",    comp: "TENS + bota de compressão",               preco: 117, perfil: ["Fadiga muscular", "Pernas pesadas", "Treino moderado"] },
    { id: "fast-recovery",   nome: "Fast Recovery",   comp: "Sauna + bota de compressão",              preco: 100, perfil: ["Treino intenso", "Prova recente", "Dor moderada"] },
    { id: "recovery-light",  nome: "Recovery Light",  comp: "Liberação miofascial + TENS",             preco: 130, perfil: ["Rigidez", "Dor localizada", "Pós-volume alto"] },
    { id: "recovery-fly",    nome: "Recovery Fly",    comp: "Liberação miofascial + bota de compressão", preco: 120, perfil: ["Tensão acumulada", "Músculos encurtados"] },
    { id: "recovery-plus",   nome: "Recovery Plus",   comp: "Sauna + liberação miofascial",            preco: 150, perfil: ["Dor alta", "Sobrecarga"] },
    { id: "recovery-power",  nome: "Recovery Power",  comp: "Sauna + TENS + bota de compressão",       preco: 170, perfil: ["Fadiga sistêmica", "Estresse elevado"] },
    { id: "recovery-prime",  nome: "Recovery Prime",  comp: "Sauna + bota + liberação miofascial",     preco: 180, perfil: ["Recuperação profunda", "Semana pesada"] },
    { id: "recovery-motion", nome: "Recovery Motion", comp: "Dry needling + liberação + bota",         preco: 160, perfil: ["Ponto específico de dor"], avaliar: true },
    { id: "recovery-max",    nome: "Recovery Max",    comp: "Dry needling + liberação + TENS",         preco: 180, perfil: ["Dor persistente em ponto específico"], avaliar: true },
    { id: "full-recovery",   nome: "Full Recovery",   comp: "Sauna + bota + TENS + liberação",         preco: 200, perfil: ["Exaustão total", "Prova importante", "Semana de carga máxima"] }
  ],
  avulsos: [
    { id: "sauna",       nome: "Sauna",                  comp: "", preco: 50 },
    { id: "bota",        nome: "Bota de compressão",     comp: "", preco: 60 },
    { id: "tens",        nome: "TENS",                   comp: "", preco: 60 },
    { id: "liberacao",   nome: "Liberação miofascial",   comp: "", preco: 150 }
  ],

  // Avaliação: 10 perguntas, cada resposta soma pontos [texto, pontos]
  perguntas: [
    { t: "Qual a intensidade do seu último treino?", o: [["Leve", 0], ["Moderado", 1], ["Intenso", 2], ["Competição ou treino muito intenso", 2]] },
    { t: "Como você avalia sua dor muscular hoje?", o: [["Nenhuma", 0], ["Leve", 1], ["Moderada", 1], ["Forte", 2]] },
    { t: "Você sente pernas pesadas ou fadiga muscular?", o: [["Não", 0], ["Pouco", 0], ["Sim", 1], ["Muito", 2]] },
    { t: "Existe algum ponto específico de dor ou contratura?", o: [["Não", 0], ["Um pouco", 1], ["Vários pontos", 2]] },
    { t: "Como está sua mobilidade hoje?", o: [["Normal", 0], ["Um pouco limitada", 1], ["Bastante limitada", 2]] },
    { t: "Qual foi seu último treino?", o: [["Descanso", 1], ["Musculação", 1], ["Corrida até 10 km", 1], ["Longão ou ciclismo", 2], ["Competição", 2]] },
    { t: "Como está seu nível de cansaço?", o: [["Nenhum", 1], ["Leve", 1], ["Moderado", 1], ["Muito cansado", 2]] },
    { t: "Você tem prova ou treino importante nas próximas 48 horas?", o: [["Não", 0], ["Sim", 1]] },
    { t: "Você sente que sua recuperação está lenta?", o: [["Não", 1], ["Um pouco", 1], ["Sim", 2]] },
    { t: "Seu principal objetivo hoje é?", o: [["Relaxar", 1], ["Diminuir dores", 1], ["Recuperar a musculatura", 1], ["Melhorar o desempenho", 2], ["Tratar um ponto específico de dor", 2]] }
  ],
  // Faixas de pontos → protocolo indicado ("avulso" = escolher um procedimento isolado)
  faixas: [
    { min: 0,  max: 5,  servico: "avulso" },
    { min: 6,  max: 7,  servico: "electro-flow" },
    { min: 8,  max: 9,  servico: "fast-recovery" },
    { min: 10, max: 11, servico: "recovery-light" },
    { min: 12, max: 12, servico: "recovery-fly" },
    { min: 13, max: 13, servico: "recovery-plus" },
    { min: 14, max: 14, servico: "recovery-power" },
    { min: 15, max: 15, servico: "recovery-prime" },
    { min: 16, max: 99, servico: "full-recovery" }
  ],
  // Sempre que marcar "ponto específico de dor" forte (pergunta 4 = vários) e objetivo = tratar ponto,
  // a equipe valida o local antes de aplicar. Texto de aviso mostrado no resultado:
  avisoAvaliacao: "Indicação orientativa. A equipe confirma o protocolo na chegada e valida qualquer ponto de dor antes de aplicar."
};
