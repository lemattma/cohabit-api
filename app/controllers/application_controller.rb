# frozen_string_literal: true

class ApplicationController < ActionController::API
  include Pagy::Backend

  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity
  rescue_from StandardError, with: :internal_server_error

  private

    def not_found
      render json: { error: "Record not found" }, status: :not_found
    end

    def unprocessable_entity(exception)
      render json: { error: exception.message }, status: :unprocessable_entity
    end

    def internal_server_error(exception)
      Rails.logger.error "Internal Server Error: #{exception.message}"
      render json: { error: "Internal server error" }, status: :internal_server_error
    end
end
