module Api
  module V1
    # Reference data the UI needs to render forms and filters.
    class MetaController < ApplicationController
      def show
        render json: {
          countries: Employee::COUNTRIES.map { |code, c| { code: code, name: c[:name], currency: c[:currency] } },
          statuses: Employee::STATUSES,
          employment_types: Employee::EMPLOYMENT_TYPES,
          job_titles: Employee.distinct.order(:job_title).pluck(:job_title)
        }
      end
    end
  end
end
