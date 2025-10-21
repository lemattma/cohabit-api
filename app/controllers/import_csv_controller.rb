# frozen_string_literal: true

class ImportCsvController < ApplicationController
  def create
    file = params[:file]
    if file.present?
      service = CsvImporterService.new(file)
      result = service.call

      # Return 200 OK if any rows were imported, even if some failed
      # Only return 422 if no rows were imported at all
      if result[:imported] > 0
        render json: result, status: :ok
      else
        render json: result, status: :unprocessable_entity
      end
    else
      render json: { error: "No file provided" }, status: :unprocessable_entity
    end
  end
end
