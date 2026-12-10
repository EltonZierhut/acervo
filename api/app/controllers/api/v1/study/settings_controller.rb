module Api
  module V1
    module Study
      class SettingsController < ApplicationController
        include Serialization

        def show
          render json: serialize_settings(::Study::Setting.current)
        end

        def update
          settings = ::Study::Setting.current
          attrs = params.require(:settings).permit(:daily_minutes, :weekly_goal, :count_weekends, :free_days_per_month)
          settings.update(attrs) ? render(json: serialize_settings(settings)) : render_errors(settings)
        end
      end
    end
  end
end
