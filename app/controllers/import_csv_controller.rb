class ImportCsvController < ApplicationController
  def create
    file = params[:file]
    if file.present?
      service = CsvImporterService.new(file)
      result = service.call
      render json: result
    else
      render json: { error: "No file provided" }, status: :unprocessable_entity
    end
  end
end
