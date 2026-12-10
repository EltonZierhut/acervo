module Api
  module V1
    module Study
      class SessionsController < ApplicationController
        include Serialization

        before_action :set_study_session, only: %i[show update destroy pause resume finish change_item]

        rescue_from ActiveRecord::RecordInvalid do |e|
          render_errors(e.record)
        end

        # GET /api/v1/study/sessions?q=termo&page=1
        def index
          scope = ::Study::Session.includes(:item).recent_first
          scope = scope.search(params[:q]) if params[:q].present?
          page = paginate(scope)
          settings = ::Study::Setting.current
          render json: { data: page[:records].map { |s| serialize_session(s, settings:) }, meta: page[:meta] }
        end

        def show
          render json: serialize_session(@study_session)
        end

        # POST /api/v1/study/sessions { session: { topic_id, item_id? } } — começa a sessão de hoje.
        def create
          attrs = params.require(:session).permit(:topic_id, :item_id)
          topic = ::Study::Topic.find(attrs[:topic_id])
          item = attrs[:item_id].present? ? topic.items.pending.find_by(id: attrs[:item_id]) : nil
          if attrs[:item_id].present? && item.nil?
            return render json: { errors: [ "Material precisa ser pendente deste tema" ], fields: { item_id: [ "precisa ser pendente deste tema" ] } },
                          status: :unprocessable_entity
          end

          study_session = ::Study::Session.start!(topic:, item:)
          render json: serialize_session(study_session), status: :created
        rescue ActiveRecord::RecordNotUnique
          render json: { errors: [ "Já existe uma sessão hoje" ], fields: {} }, status: :unprocessable_entity
        end

        # PATCH /api/v1/study/sessions/:id { session: { learning, rating } } — corrige uma sessão concluída.
        def update
          unless @study_session.done?
            return render json: { errors: [ "Só dá para editar uma sessão concluída" ], fields: {} }, status: :unprocessable_entity
          end

          attrs = params.require(:session).permit(:learning, :rating)
          @study_session.update(attrs) ? render(json: serialize_session(@study_session)) : render_errors(@study_session)
        end

        def destroy
          @study_session.destroy
          head :no_content
        end

        def pause
          render json: serialize_session(@study_session.pause!)
        end

        def resume
          render json: serialize_session(@study_session.resume!)
        end

        # POST /api/v1/study/sessions/:id/finish { session: { learning, rating?, item_done? } }
        def finish
          attrs = params.require(:session).permit(:learning, :rating, :item_done)
          @study_session.finish!(learning: attrs[:learning], rating: attrs[:rating], item_done: attrs[:item_done])
          render json: { session: serialize_session(@study_session.reload), progress: ::Study::Progress.new.to_h }
        end

        # POST /api/v1/study/sessions/:id/change_item { item_id } — troca o material da sessão em andamento.
        def change_item
          item = ::Study::Item.find_by(id: params[:item_id])
          if item.nil?
            return render json: { errors: [ "Material não encontrado" ], fields: { item_id: [ "não encontrado" ] } },
                          status: :unprocessable_entity
          end

          @study_session.change_item!(item)
          render json: serialize_session(@study_session.reload)
        end

        private

        def set_study_session
          @study_session = ::Study::Session.find(params[:id])
        end
      end
    end
  end
end
