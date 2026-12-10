module Study
  # Sequência, meta da semana e folgas restantes, calculadas na hora a partir das sessões (spec 011, História 3).
  class Progress
    LOOKBACK_DAYS = 400
    WEEKEND = [ 0, 6 ].freeze

    attr_reader :date, :settings

    def initialize(date: StudyDay.today, settings: Setting.current)
      @date = date
      @settings = settings
    end

    def to_h
      { streak:, week_done:, week_goal: settings.weekly_goal, free_days_left:, min_minutes: settings.min_minutes }
    end

    # Hoje sem estudo não quebra; volta dia a dia até o primeiro dia exigido sem estudo nem folga.
    def streak
      days = sessions_by_date
      return 0 if days.empty?

      first_day = days.keys.min
      count = counts?(days[date]) ? 1 : 0
      day = date - 1
      while day >= first_day
        session = days[day]
        if counts?(session)
          count += 1
        elsif session&.free_day? || !required?(day)
          # folga ou fim de semana não exigido: não soma nem quebra
        else
          break
        end
        day -= 1
      end
      count
    end

    # Sessões que contam de segunda até hoje.
    def week_done
      monday = date - ((date.wday - 1) % 7)
      sessions_by_date.count { |day, session| day >= monday && day <= date && counts?(session) }
    end

    def free_days_left
      used = Session.where(status: "skipped", free_day: true, study_date: date.beginning_of_month..date.end_of_month).count
      [ settings.free_days_per_month - used, 0 ].max
    end

    private

    def required?(day)
      settings.count_weekends || !WEEKEND.include?(day.wday)
    end

    def counts?(session)
      session.present? && session.counts?(settings.min_minutes)
    end

    def sessions_by_date
      @sessions_by_date ||= Session.where(study_date: (date - LOOKBACK_DAYS)..date).index_by(&:study_date)
    end
  end
end
