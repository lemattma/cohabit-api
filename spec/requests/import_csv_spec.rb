require 'rails_helper'

RSpec.describe "Import requests", type: :request do
  describe "POST /import_csv" do
    context "when no file is provided" do
      it "returns an error with unprocessable entity status" do
        post "/import_csv"

        expect(response).to have_http_status(:unprocessable_entity)
        json_response = JSON.parse(response.body)
        expect(json_response).to eq({ "error" => "No file provided" })
      end
    end
  end
end
