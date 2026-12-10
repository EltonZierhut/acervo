module Study
  # O dia de estudo vira às 4h (no fuso da aplicação): quem estuda de madrugada continua no dia anterior.
  # Igual ao dos Flashcards, mas próprio do módulo (princípio I: módulos não importam uns dos outros).
  module StudyDay
    ROLLOVER_HOUR = 4

    module_function

    def today(now = Time.current)
      now = now.in_time_zone
      now.hour < ROLLOVER_HOUR ? now.to_date - 1 : now.to_date
    end
  end
end
