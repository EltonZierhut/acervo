module Study
  # Configuração da rotina, em registro único.
  class Setting < ApplicationRecord
    validates :daily_minutes, numericality: { only_integer: true, in: 5..240 }
    validates :weekly_goal, numericality: { only_integer: true, in: 1..7 }
    validates :free_days_per_month, numericality: { only_integer: true, in: 0..10 }
    validates :count_weekends, inclusion: { in: [ true, false ] }

    def self.current
      order(:id).first || create!
    end

    # Minutos mínimos para a sessão contar na sequência.
    def min_minutes
      [ Session::MIN_MINUTES, daily_minutes ].min
    end
  end
end
