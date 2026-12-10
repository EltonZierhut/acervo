module Study
  # Tema da trilha, com os dias da semana em que aparece (0 = domingo … 6 = sábado).
  class Topic < ApplicationRecord
    FOCUS_MAX = 2_000

    has_many :items, -> { order(:position, :id) }, dependent: nil # o banco apaga em cascata
    has_many :sessions, dependent: nil # o banco deixa topic_id nulo; o histórico guarda o nome

    normalizes :name, with: ->(value) { value.to_s.strip }
    normalizes :focus, with: ->(value) { value.to_s.strip.presence }
    normalizes :weekdays, with: ->(value) { Array(value).map { |day| Integer(day, exception: false) }.compact.uniq.sort }

    validates :name, presence: true, length: { maximum: 100 }, uniqueness: { case_sensitive: false }
    validates :focus, length: { maximum: FOCUS_MAX }
    validates :position, numericality: { only_integer: true, greater_than: 0 }
    validate :weekdays_in_range
    validate :no_null_bytes

    before_validation :append_to_end, on: :create

    scope :ordered, -> { order(:position, :id) }
    scope :on_weekday, ->(wday) { where("? = ANY(weekdays)", wday) }

    # Troca de lugar com o tema vizinho. Devolve false se já estiver na ponta.
    def move!(direction)
      siblings = self.class.ordered.to_a
      index = siblings.index(self)
      target = direction.to_s == "up" ? index - 1 : index + 1
      return false if target.negative? || target >= siblings.size

      siblings[index], siblings[target] = siblings[target], siblings[index]
      transaction do
        siblings.each_with_index do |topic, i|
          topic.update_columns(position: i + 1, updated_at: Time.current) if topic.position != i + 1
        end
      end
      true
    end

    def next_item
      items.pending.first
    end

    # { topic_id => data da última sessão concluída ou em andamento }
    def self.last_studied_on(ids = nil)
      scope = Session.where(status: %w[in_progress done]).where.not(topic_id: nil)
      scope = scope.where(topic_id: ids) if ids
      scope.group(:topic_id).maximum(:study_date)
    end

    private

    def append_to_end
      self.position ||= (self.class.maximum(:position) || 0) + 1
    end

    def weekdays_in_range
      errors.add(:weekdays, "precisa ter só dias de 0 (domingo) a 6 (sábado)") unless weekdays.all? { |day| (0..6).cover?(day) }
    end

    def no_null_bytes
      errors.add(:base, "tem caracteres inválidos") if [ name, focus ].any? { |value| value.to_s.include?("\0") }
    end
  end
end
