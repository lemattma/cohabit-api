require 'rails_helper'

RSpec.describe "People", type: :request do
  describe "GET /people" do
    context "when there are no people" do
      before do
        Person.destroy_all
      end

      it "returns an empty array" do
        get "/people"

        expect(response).to have_http_status(:ok)
        expect(JSON.parse(response.body)).to eq([])
      end
    end

    context "when there are people in the database" do
      let!(:person1) { Person.create!(first_name: "John", last_name: "Doe", species: "Human", gender: "Male", weapon: "Sword", vehicle: "Horse") }
      let!(:person2) { Person.create!(first_name: "Jane", last_name: "Smith", species: "Human", gender: "Female", weapon: "Bow", vehicle: "Dragon") }
      let!(:location1) { Location.create!(name: "New York") }
      let!(:location2) { Location.create!(name: "San Francisco") }
      let!(:affiliation1) { Affiliation.create!(name: "Tech Corp") }
      let!(:affiliation2) { Affiliation.create!(name: "Startup Inc") }

      before do
        # Clear existing data and associate locations and affiliations with people
        Person.destroy_all
        Location.destroy_all
        Affiliation.destroy_all

        # Recreate our test data
        person1 = Person.create!(first_name: "John", last_name: "Doe", species: "Human", gender: "Male", weapon: "Sword", vehicle: "Horse")
        person2 = Person.create!(first_name: "Jane", last_name: "Smith", species: "Human", gender: "Female", weapon: "Bow", vehicle: "Dragon")
        location1 = Location.create!(name: "New York")
        location2 = Location.create!(name: "San Francisco")
        affiliation1 = Affiliation.create!(name: "Tech Corp")
        affiliation2 = Affiliation.create!(name: "Startup Inc")

        person1.locations << location1
        person1.affiliations << affiliation1
        person1.locations << location2
        person1.affiliations << affiliation2

        person2.locations << location1
        person2.affiliations << affiliation1
      end

      it "returns all people with their associations" do
        get "/people"

        expect(response).to have_http_status(:ok)

        json_response = JSON.parse(response.body)

        expect(json_response).to be_an(Array)
        expect(json_response.length).to eq(2)

        # Check that the response includes the expected fields
        expect(json_response.first).to eq(
          "first_name" => "John",
          "last_name" => "Doe",
          "species" => "Human",
          "gender" => "Male",
          "weapon" => "Sword",
          "vehicle" => "Horse",
          "location_names" => "New York, San Francisco",
          "affiliation_names" => "Tech Corp, Startup Inc"
        )
      end
    end
  end
end
