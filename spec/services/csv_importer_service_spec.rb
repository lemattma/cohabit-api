require "rails_helper"

RSpec.describe CsvImporterService, type: :service do
  before(:each) do
    # Clear existing data
    Person.destroy_all
    Location.destroy_all
    Affiliation.destroy_all
  end

  describe "#call" do
    context "with valid CSV" do
      it "imports valid csv" do
        file_path = Rails.root.join("test", "fixtures", "files", "valid_people.csv")
        service = CsvImporterService.new(file_path)
        result = service.call

        expect(result[:success]).to be true
        expect(result[:imported]).to eq(4)
        expect(result[:failed]).to eq(0)
        expect(result[:errors]).to be_empty

        # Verify people were created
        expect(Person.count).to eq(4)
        darth_vader = Person.find_by(first_name: "Darth", last_name: "Vader")
        chewbacca = Person.find_by(first_name: "Chewbacca")
        yoda = Person.find_by(first_name: "Yoda")
        obi_wan = Person.find_by(last_name: "Kenobi")

        # Verify Darth Vader
        expect(darth_vader).not_to be_nil
        expect(darth_vader.species).to eq("Human")
        expect(darth_vader.gender).to eq("Male")
        expect(darth_vader.weapon).to eq("Lightsaber")
        expect(darth_vader.vehicle).to eq("Tiefighter")
        expect(darth_vader.locations.count).to eq(2)
        expect(darth_vader.locations.pluck(:name)).to include("Death Star")
        expect(darth_vader.locations.pluck(:name)).to include("Tatooine")
        expect(darth_vader.affiliations.count).to eq(1)
        expect(darth_vader.affiliations.pluck(:name)).to include("Sith")

        # Verify Chewbacca
        expect(chewbacca).not_to be_nil
        expect(chewbacca.first_name).to eq("Chewbacca")
        expect(chewbacca.last_name).to be_nil
        expect(chewbacca.species).to eq("Wookie")
        expect(chewbacca.gender).to eq("Male")
        expect(chewbacca.weapon).to eq("Bowcaster")
        expect(chewbacca.vehicle).to eq("Millennium Falcon")
        expect(chewbacca.locations.count).to eq(1)
        expect(chewbacca.locations.pluck(:name)).to include("Kashyyk")
        expect(chewbacca.affiliations.count).to eq(1)
        expect(chewbacca.affiliations.pluck(:name)).to include("Rebel Alliance")

        # Verify Yoda
        expect(yoda).not_to be_nil
        expect(yoda.first_name).to eq("Yoda")
        expect(yoda.last_name).to be_nil
        expect(yoda.species).to eq("Unknown")
        expect(yoda.gender).to eq("Female")
        expect(yoda.weapon).to eq("Lightsaber")
        expect(yoda.vehicle).to be_nil
        expect(yoda.locations.count).to eq(1)
        expect(yoda.locations.pluck(:name)).to include("Yoda's Hutt")
        expect(yoda.affiliations.count).to eq(1)
        expect(yoda.affiliations.pluck(:name)).to include("Jedi Order")

        # Verify Obi-Wan Kenobi
        expect(obi_wan).not_to be_nil
        # verify name with hyphen
        expect(obi_wan.first_name).to eq("Obi-Wan")
        expect(obi_wan.last_name).to eq("Kenobi")
        expect(obi_wan.gender).to eq("Male")

        # Verify locations were created
        expect(Location.count).to eq(5)
        expect(Location.pluck(:name)).to include("Death Star")
        expect(Location.pluck(:name)).to include("Tatooine")
        expect(Location.pluck(:name)).to include("Kashyyk")
        expect(Location.pluck(:name)).to include("Yoda's Hutt")
        expect(Location.pluck(:name)).to include("Stewjon")
      end

      it "creates or finds locations" do
        # Create a location that will be referenced again
        existing_location = Location.create!(name: "Death Star")

        file_path = Rails.root.join("test", "fixtures", "files", "valid_people.csv")
        service = CsvImporterService.new(file_path)
        service.call

        # Should not create duplicate locations
        death_star_locations = Location.where(name: "Death Star")

        expect(death_star_locations.count).to eq(1)
        expect(death_star_locations.first.id).to eq(existing_location.id)
      end

      it "creates or finds affiliations" do
        # Create an affiliation that will be referenced again
        existing_affiliation = Affiliation.create!(name: "Sith")

        file_path = Rails.root.join("test", "fixtures", "files", "valid_people.csv")
        service = CsvImporterService.new(file_path)
        service.call

        # Should not create duplicate affiliations
        sith_affiliations = Affiliation.where(name: "Sith")
        expect(sith_affiliations.count).to eq(1)
        expect(sith_affiliations.first.id).to eq(existing_affiliation.id)
      end

      it "handles multiple affiliations" do
        # Create a CSV with multiple affiliations
        multi_affiliation_file = Tempfile.new([ 'multi_affiliation', '.csv' ])
        multi_affiliation_file.write("Name,Location,Species,Gender,Affiliations,Weapon,Vehicle\n")
        multi_affiliation_file.write("Test Person,Test Location,Human,Male,\"Jedi Order, Rebel Alliance\",Lightsaber,Test Vehicle\n")
        multi_affiliation_file.close

        service = CsvImporterService.new(multi_affiliation_file.path)
        result = service.call

        expect(result[:success]).to be true
        expect(result[:imported]).to eq(1)

        person = Person.find_by(first_name: "Test", last_name: "Person")
        expect(person).not_to be_nil
        expect(person.affiliations.count).to eq(2)
        expect(person.affiliations.pluck(:name)).to include("Jedi Order")
        expect(person.affiliations.pluck(:name)).to include("Rebel Alliance")

        multi_affiliation_file.unlink
      end
    end

    context "with invalid CSV" do
      it "imports with missing required fields" do
        file_path = Rails.root.join("test", "fixtures", "files", "invalid_people.csv")
        service = CsvImporterService.new(file_path)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:imported]).to eq(0)
        expect(result[:failed]).to eq(3)
        expect(result[:errors].length).to eq(3)

        # Verify error messages contain row numbers
        expect(result[:errors]).to include(hash_including(row: 1))
        expect(result[:errors]).to include(hash_including(row: 2))
        expect(result[:errors]).to include(hash_including(row: 3))
      end

      it "returns detailed errors" do
        file_path = Rails.root.join("test", "fixtures", "files", "mixed_people.csv")
        service = CsvImporterService.new(file_path)
        result = service.call

        expect(result[:success]).to be true
        expect(result[:imported]).to eq(2)  # Darth Vader and Yoda should succeed
        expect(result[:failed]).to eq(1)    # Chewbacca should fail (missing gender)
        expect(result[:errors].length).to eq(1)

        # Verify error details
        error = result[:errors].first
        expect(error[:row]).to eq(2)  # Chewbacca is on row 2
        expect(error[:message]).to include("Gender can't be blank")
      end

      it "handles malformed csv" do
        # Create a malformed CSV file
        malformed_file = Tempfile.new([ 'malformed', '.csv' ])
        malformed_file.write("Name,Location,Species,Gender\n\"Unclosed quote,Human,Male")
        malformed_file.close

        service = CsvImporterService.new(malformed_file.path)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:imported]).to eq(0)
        expect(result[:failed]).to eq(0)
        expect(result[:errors].length).to eq(1)
        expect(result[:errors].first[:message]).to include("Invalid CSV format")

        malformed_file.unlink
      end
    end

    context "with edge cases" do
      it "imports empty csv" do
        # Create an empty CSV file
        empty_file = Tempfile.new([ 'empty', '.csv' ])
        empty_file.write("Name,Location,Species,Gender,Affiliations,Weapon,Vehicle\n")
        empty_file.close

        service = CsvImporterService.new(empty_file.path)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:imported]).to eq(0)
        expect(result[:failed]).to eq(0)
        expect(result[:errors]).to be_empty

        empty_file.unlink
      end

      it "imports with nil file" do
        service = CsvImporterService.new(nil)
        result = service.call

        expect(result[:success]).to be false
        expect(result[:imported]).to eq(0)
        expect(result[:failed]).to eq(0)
        expect(result[:errors]).to be_empty
      end
    end
  end
end
