module Api
  module V1
    class EmployeesController < ApplicationController
      DEFAULT_PER_PAGE = 25
      MAX_PER_PAGE = 100

      before_action :set_employee, only: %i[show update destroy]

      def index
        scope = filtered_scope
        page = [params.fetch(:page, 1).to_i, 1].max
        per_page = params.fetch(:per_page, DEFAULT_PER_PAGE).to_i.clamp(1, MAX_PER_PAGE)
        total = scope.count
        rows = scope.order(:full_name, :id).limit(per_page).offset((page - 1) * per_page)

        render json: {
          data: rows.map(&:as_api),
          meta: { page: page, per_page: per_page, total: total, total_pages: (total / per_page.to_f).ceil }
        }
      end

      def show
        render json: @employee.as_api
      end

      def create
        employee = Employee.new(employee_params)
        if employee.save
          render json: employee.as_api, status: 201
        else
          render_errors(employee)
        end
      end

      def update
        if @employee.update(employee_params)
          render json: @employee.as_api
        else
          render_errors(@employee)
        end
      end

      def destroy
        @employee.destroy!
        head :no_content
      end

      private

      def set_employee
        @employee = Employee.find(params[:id])
      end

      def filtered_scope
        scope = Employee.search(params[:q])
        %i[country job_title status].each do |key|
          scope = scope.where(key => params[key]) if params[key].present?
        end
        scope
      end

      def employee_params
        params.require(:employee).permit(
          :full_name, :job_title, :country, :salary, :department,
          :email, :hired_on, :employment_type, :status
        )
      end

      def render_errors(record)
        render json: { errors: record.errors.to_hash }, status: 422
      end
    end
  end
end
