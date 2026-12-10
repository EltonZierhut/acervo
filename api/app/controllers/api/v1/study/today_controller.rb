module Api
  module V1
    module Study
      class TodayController < ApplicationController
        include Serialization

        # GET /api/v1/study/today
        def show
          render json: today_payload
        end

        # POST /api/v1/study/today/skip { free_day: true | false }
        def skip
          ::Study::Session.skip!(free_day: ActiveModel::Type::Boolean.new.cast(params[:free_day]) || false)
          render json: today_payload, status: :created
        rescue ActiveRecord::RecordInvalid => e
          render_errors(e.record)
        end
      end
    end
  end
end
