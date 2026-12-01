class ApplicationController < ActionController::API
  rescue_from ActiveRecord::RecordNotFound do
    render json: { error: "Not found" }, status: 404
  end

  rescue_from ActionController::ParameterMissing do |e|
    render json: { error: e.message }, status: 400
  end
end
