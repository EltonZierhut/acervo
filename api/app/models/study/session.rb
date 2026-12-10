module Study
  # O estudo de um dia (ou o registro de que o dia foi pulado ou foi folga). Uma por dia de estudo.
  #
  # O timer fica no servidor: elapsed_seconds guarda os trechos já fechados e running_since o início do trecho
  # atual (vazio = pausado). Assim ele continua depois de recarregar a página ou trocar de aparelho.
  class Session < ApplicationRecord
    include Searchable

    STATUSES = %w[in_progress done skipped].freeze
    MIN_MINUTES = 20
    LEARNING_MAX = 1_000

    belongs_to :topic, optional: true
    belongs_to :item, optional: true

    searchable_partial_columns :learning, :topic_name, :item_title

    normalizes :learning, with: ->(value) { value.to_s.strip.presence }

    validates :study_date, presence: true, uniqueness: true
    validates :status, inclusion: { in: STATUSES }
    validates :topic_name, presence: true, unless: :skipped?
    validates :learning, length: { maximum: LEARNING_MAX }
    validates :learning, presence: { message: "precisa ser preenchido para encerrar" }, if: :done?
    validates :rating, numericality: { only_integer: true, in: 1..5 }, allow_nil: true
    validates :elapsed_seconds, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
    validate :free_day_only_when_skipped
    validate :no_null_bytes

    scope :recent_first, -> { order(study_date: :desc, id: :desc) }

    STATUSES.each do |name|
      define_method(:"#{name}?") { status == name }
    end

    def self.for_day(date)
      find_by(study_date: date)
    end

    # Começa a sessão de hoje com o tema (e o material) escolhidos. Uma sessão pulada no mesmo dia dá lugar a esta.
    def self.start!(topic:, item: nil, date: StudyDay.today, now: Time.current)
      item ||= topic.next_item
      transaction do
        existing = for_day(date)
        if existing&.skipped?
          existing.destroy!
        elsif existing
          session = new(study_date: date, topic:)
          session.errors.add(:base, "Já existe uma sessão hoje")
          raise ActiveRecord::RecordInvalid, session
        end

        create!(study_date: date, topic:, topic_name: topic.name, item:, item_title: item&.title,
                status: "in_progress", running_since: now)
      end
    end

    # Pula o dia; com free_day, é folga e não quebra a sequência.
    def self.skip!(free_day:, date: StudyDay.today)
      transaction do
        existing = for_day(date)
        session = new(study_date: date, status: "skipped", free_day:)
        if existing && !existing.skipped?
          session.errors.add(:base, "Hoje já tem uma sessão #{existing.done? ? 'concluída' : 'em andamento'}")
          raise ActiveRecord::RecordInvalid, session
        end
        if free_day && Progress.new(date:).free_days_left <= (existing&.free_day? ? -1 : 0)
          session.errors.add(:free_day, "acabaram as folgas deste mês")
          raise ActiveRecord::RecordInvalid, session
        end

        existing&.destroy!
        session.save!
        session
      end
    end

    def running?
      running_since.present?
    end

    def seconds_studied(now = Time.current)
      elapsed_seconds + (running? ? [ (now - running_since).floor, 0 ].max : 0)
    end

    def pause!(now = Time.current)
      return self unless in_progress? && running?

      update!(elapsed_seconds: seconds_studied(now), running_since: nil)
      self
    end

    def resume!(now = Time.current)
      return self unless in_progress? && !running?

      update!(running_since: now)
      self
    end

    # Troca o material da sessão em andamento por outro pendente do mesmo tema.
    def change_item!(new_item)
      unless in_progress?
        errors.add(:base, "Só dá para trocar o material de uma sessão em andamento")
        raise ActiveRecord::RecordInvalid, self
      end
      if topic.nil? || new_item.topic_id != topic_id || new_item.done?
        errors.add(:item_id, "precisa ser pendente do tema da sessão")
        raise ActiveRecord::RecordInvalid, self
      end

      update!(item: new_item, item_title: new_item.title)
      self
    end

    # Fecha o trecho atual e conclui. Com item_done, o material sai da fila.
    def finish!(learning:, rating: nil, item_done: false, now: Time.current)
      unless in_progress?
        errors.add(:base, "Só dá para encerrar uma sessão em andamento")
        raise ActiveRecord::RecordInvalid, self
      end

      transaction do
        update!(elapsed_seconds: seconds_studied(now), running_since: nil, status: "done", finished_at: now,
                learning:, rating: rating.presence)
        item.update!(done_at: now) if ActiveModel::Type::Boolean.new.cast(item_done) && item && !item.done?
      end
      self
    end

    # Conta para a sequência: concluída e com o tempo mínimo.
    def counts?(min_minutes = Setting.current.min_minutes)
      done? && elapsed_seconds >= min_minutes * 60
    end

    private

    def free_day_only_when_skipped
      errors.add(:free_day, "só vale para dia pulado") if free_day && !skipped?
    end

    def no_null_bytes
      values = [ learning, topic_name, item_title ]
      errors.add(:base, "tem caracteres inválidos") if values.any? { |value| value.to_s.include?("\0") }
    end
  end
end
