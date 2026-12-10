module Study
  # Trilha inicial "rumo a staff", criada a pedido quando ainda não há temas (spec 011, FR-003).
  module DefaultTrack
    TOPICS = [
      { name: "Arquitetura e system design", weekdays: [ 1 ],
        focus: "Trade-offs, sistemas distribuídos e padrões de integração.",
        item: { kind: "exercise", title: "Desenhar um sistema do time para 10x de tráfego",
                exercise: "Escolha um sistema que você conhece bem e desenhe como ele aguentaria 10 vezes o tráfego de hoje.",
                closing_question: "Quais são os 3 maiores riscos desse desenho?" } },
      { name: "Escrita técnica", weekdays: [ 2 ],
        focus: "Design docs, RFCs e ADRs: a principal ferramenta de influência de um staff.",
        item: { kind: "exercise", title: "Escrever o contexto e as alternativas de um ADR",
                exercise: "Pegue uma decisão técnica em aberto no time e escreva o contexto e pelo menos duas alternativas.",
                closing_question: "Que informação falta para alguém de fora do time decidir?" } },
      { name: "Profundidade técnica", weekdays: [ 3 ],
        focus: "Um assunto por mês: observabilidade, performance, uma linguagem nova.",
        item: { kind: "other", title: "Escolher o assunto do mês",
                exercise: "Liste três assuntos que fariam diferença no seu time e escolha um para o mês.",
                closing_question: "Como você vai saber, no fim do mês, que aprendeu o assunto?" } },
      { name: "Liderança sem autoridade", weekdays: [ 4 ],
        focus: "Influência, alinhamento entre times e mentoria.",
        item: { kind: "book", title: "The Staff Engineer's Path (Tanya Reilly), capítulo 1",
                exercise: "Leia o capítulo e anote os pontos que se aplicam ao seu contexto.",
                closing_question: "Qual comportamento de staff você pode praticar já nesta semana?" } },
      { name: "Aplicação no trabalho", weekdays: [ 5 ],
        focus: "Usar os 30 minutos num problema real do time.",
        item: { kind: "real_case", title: "Um problema aberto do time",
                exercise: "Escolha um problema real em aberto e avance nele com o que estudou na semana.",
                closing_question: "O que mudou na sua visão do problema?" } }
    ].freeze

    module_function

    # Devolve os temas criados, ou nil se já existirem temas. O índice único do nome barra uma chamada simultânea.
    def create!
      Topic.transaction do
        return nil if Topic.exists?

        TOPICS.map do |attrs|
          topic = Topic.create!(attrs.except(:item))
          topic.items.create!(attrs[:item])
          topic
        end
      end
    end
  end
end
