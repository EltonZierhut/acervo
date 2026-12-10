module Study
  # Sessão sugerida para o dia, sem gravar nada: entre os temas agendados para o dia da semana, o estudado há mais
  # tempo (nunca estudado primeiro, depois a posição na trilha), com o primeiro material pendente.
  class Suggestion
    Result = Struct.new(:topic, :item, keyword_init: true)

    def initialize(date: StudyDay.today)
      @date = date
    end

    def call
      topics = Topic.on_weekday(@date.wday).ordered.to_a
      return nil if topics.empty?

      last = Topic.last_studied_on(topics.map(&:id))
      topic = topics.min_by { |t| [ last[t.id] || Date.new(1970, 1, 1), t.position, t.id ] }
      Result.new(topic:, item: topic.next_item)
    end
  end
end
