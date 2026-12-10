module Api
  module V1
    module Study
      class ItemsController < ApplicationController
        include Serialization

        before_action :set_item, only: %i[update destroy move]

        # GET /api/v1/study/topics/:topic_id/items — pendentes na ordem da fila, depois os concluídos.
        def index
          topic = ::Study::Topic.find(params[:topic_id])
          render json: { data: items_of(topic) }
        end

        def create
          topic = ::Study::Topic.find(params[:topic_id])
          item = topic.items.new(item_params)
          item.save ? render(json: serialize_item(item), status: :created) : render_errors(item)
        end

        def update
          @item.update(item_params) ? render(json: serialize_item(@item)) : render_errors(@item)
        end

        def destroy
          @item.destroy
          head :no_content
        end

        # POST /api/v1/study/items/:id/move { direction: "up" | "down" } — devolve os materiais do tema.
        def move
          unless %w[up down].include?(params[:direction])
            return render json: { error: "Direção precisa ser up ou down" }, status: :bad_request
          end

          @item.move!(params[:direction])
          render json: { data: items_of(@item.topic) }
        end

        private

        def set_item
          @item = ::Study::Item.find(params[:id])
        end

        def items_of(topic)
          (topic.items.pending.to_a + topic.items.done.to_a).map { |item| serialize_item(item) }
        end

        def item_params
          params.require(:item).permit(:kind, :title, :url, :exercise, :closing_question, :done)
        end
      end
    end
  end
end
