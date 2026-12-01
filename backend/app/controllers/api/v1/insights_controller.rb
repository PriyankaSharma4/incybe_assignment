module Api
  module V1
    class InsightsController < ApplicationController
      def overview
        render json: { data: Insights::CountryOverview.call }
      end

      def country
        code = params[:country].to_s.upcase
        return render(json: { error: "Unknown country" }, status: 422) unless Employee::COUNTRIES.key?(code)

        render json: {
          country: code,
          currency: Employee::COUNTRIES[code][:currency],
          stats: Insights::CountryStats.call(country: code),
          titles: Insights::TitleStats.call(country: code),
          outliers: Insights::Outliers.call(country: code)
        }
      end
    end
  end
end
