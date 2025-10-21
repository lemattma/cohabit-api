# frozen_string_literal: true

class ImportCsvController < ApplicationController
  def create
    file = params[:file]

    if file.present?
      service = CsvImporterService.new(file)
      result = service.call
      render json: result, status: :ok
    else
      render json: { error: "No file provided" }, status: :unprocessable_entity
    end
  end
end
