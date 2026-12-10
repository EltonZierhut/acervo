module Api
  module V1
    module Study
      # JSON do módulo, conforme specs/011-study-module/contracts/study-api.md.
      module Serialization
        private

        def serialize_topic(topic, pending: nil, last_studied_on: nil)
          topic.as_json(only: %i[id name focus weekdays position created_at updated_at])
            .merge("pending_items" => pending || topic.items.pending.count,
                   "last_studied_on" => last_studied_on || ::Study::Topic.last_studied_on([ topic.id ])[topic.id])
        end

        def serialize_topics(topics)
          topics = topics.to_a
          ids = topics.map(&:id)
          pending = ::Study::Item.where(topic_id: ids, done_at: nil).group(:topic_id).count
          last = ::Study::Topic.last_studied_on(ids)
          topics.map { |topic| serialize_topic(topic, pending: pending.fetch(topic.id, 0), last_studied_on: last[topic.id]) }
        end

        def serialize_item(item)
          item.as_json(only: %i[id topic_id kind title url exercise closing_question position done_at created_at updated_at])
        end

        def serialize_session(session, settings: ::Study::Setting.current)
          session.as_json(only: %i[id study_date status topic_id topic_name item_id item_title elapsed_seconds running_since
                                   finished_at learning rating free_day created_at updated_at])
            .merge("item" => session.item && serialize_item(session.item),
                   "counts" => session.counts?(settings.min_minutes))
        end

        def serialize_settings(settings)
          settings.as_json(only: %i[daily_minutes weekly_goal count_weekends free_days_per_month])
        end

        UPCOMING_LIMIT = 3

        # Próximos materiais pendentes do tema do dia (o da sessão em andamento ou o da sugestão), sem o atual.
        def upcoming_items(session, suggestion)
          if session&.in_progress?
            topic_id, current_id = session.topic_id, session.item_id
          elsif suggestion
            topic_id, current_id = suggestion.topic.id, suggestion.item&.id
          end
          return [] unless topic_id

          ::Study::Item.where(topic_id:).pending.where.not(id: current_id).limit(UPCOMING_LIMIT).map { |item| serialize_item(item) }
        end

        def today_payload
          date = ::Study::StudyDay.today
          settings = ::Study::Setting.current
          session = ::Study::Session.includes(:item).for_day(date)
          suggestion = session&.in_progress? || session&.done? ? nil : ::Study::Suggestion.new(date:).call
          {
            study_date: date,
            session: session && serialize_session(session, settings:),
            suggestion: suggestion && { topic: serialize_topic(suggestion.topic), item: suggestion.item && serialize_item(suggestion.item) },
            upcoming: upcoming_items(session, suggestion),
            topics_count: ::Study::Topic.count,
            progress: ::Study::Progress.new(date:, settings:).to_h,
            settings: serialize_settings(settings)
          }
        end
      end
    end
  end
end
