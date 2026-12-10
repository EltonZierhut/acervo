module Api
  module V1
    module Study
      class TopicsController < ApplicationController
        include Serialization

        before_action :set_topic, only: %i[update destroy move]

        def index
          render json: { data: serialize_topics(::Study::Topic.ordered) }
        end

        def create
          topic = ::Study::Topic.new(topic_params)
          topic.save ? render(json: serialize_topic(topic), status: :created) : render_errors(topic)
        end

        def update
          @topic.update(topic_params) ? render(json: serialize_topic(@topic)) : render_errors(@topic)
        end

        def destroy
          @topic.destroy
          head :no_content
        end

        # POST /api/v1/study/topics/:id/move { direction: "up" | "down" } — devolve a trilha reordenada.
        def move
          unless %w[up down].include?(params[:direction])
            return render json: { error: "Direção precisa ser up ou down" }, status: :bad_request
          end

          @topic.move!(params[:direction])
          render json: { data: serialize_topics(::Study::Topic.ordered) }
        end

        # POST /api/v1/study/topics/defaults — trilha inicial "rumo a staff", só sem temas.
        def defaults
          created = ::Study::DefaultTrack.create!
          return render json: { errors: [ "A trilha já tem temas" ], fields: {} }, status: :unprocessable_entity if created.nil?

          render json: { data: serialize_topics(::Study::Topic.ordered) }, status: :created
        rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
          render json: { errors: [ "A trilha já tem temas" ], fields: {} }, status: :unprocessable_entity
        end

        private

        def set_topic
          @topic = ::Study::Topic.find(params[:id])
        end

        def topic_params
          params.require(:topic).permit(:name, :focus, weekdays: [])
        end
      end
    end
  end
end
