module Study
  # Material da fila de um tema. done_at vazio = pendente.
  class Item < ApplicationRecord
    include Searchable

    KINDS = %w[book article video course exercise real_case other].freeze

    belongs_to :topic

    searchable_partial_columns :title

    normalizes :title, with: ->(value) { value.to_s.strip }
    normalizes :url, with: ->(value) { value.to_s.strip.presence }
    normalizes :exercise, :closing_question, with: ->(value) { value.to_s.strip.presence }

    validates :kind, inclusion: { in: KINDS }
    validates :title, presence: true, length: { maximum: 200 }
    validates :url, length: { maximum: 2_000 }, format: { with: %r{\Ahttps?://\S+\z}i, message: "precisa ser um endereço http(s)" },
                    allow_nil: true
    validates :exercise, length: { maximum: 5_000 }
    validates :closing_question, length: { maximum: 1_000 }
    validates :position, numericality: { only_integer: true, greater_than: 0 }
    validate :no_null_bytes

    before_validation :append_to_end, on: :create

    scope :pending, -> { where(done_at: nil).reorder(:position, :id) }
    scope :done, -> { where.not(done_at: nil).reorder(done_at: :desc, id: :desc) }

    def done?
      done_at.present?
    end

    # Aceita done: true/false vindo da API.
    def done=(value)
      flag = ActiveModel::Type::Boolean.new.cast(value)
      self.done_at = flag ? (done_at || Time.current) : nil
    end

    # Troca de lugar com o material pendente vizinho do mesmo tema.
    def move!(direction)
      siblings = topic.items.pending.to_a
      index = siblings.index(self)
      return false if index.nil?

      target = direction.to_s == "up" ? index - 1 : index + 1
      return false if target.negative? || target >= siblings.size

      siblings[index], siblings[target] = siblings[target], siblings[index]
      transaction do
        siblings.each_with_index do |item, i|
          item.update_columns(position: i + 1, updated_at: Time.current) if item.position != i + 1
        end
      end
      true
    end

    private

    def append_to_end
      return if position.present? || topic.nil?

      self.position = (topic.items.maximum(:position) || 0) + 1
    end

    def no_null_bytes
      values = [ title, url, exercise, closing_question ]
      errors.add(:base, "tem caracteres inválidos") if values.any? { |value| value.to_s.include?("\0") }
    end
  end
end
