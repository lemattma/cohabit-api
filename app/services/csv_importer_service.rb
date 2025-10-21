# frozen_string_literal: true

require "csv"

class CsvImporterService
  def initialize(file)
    @file = file
    @imported = 0
    @failed = 0
    @errors = []
  end

  def call
    return { success: false, imported: 0, failed: 0, errors: [] } if @file.nil?

    ActiveRecord::Base.transaction do
      begin
        CSV.foreach(@file, headers: true).with_index(1) do |row, row_number|
          import_row(row, row_number)
        end
      rescue CSV::MalformedCSVError => e
        @errors << { row: 0, message: "Invalid CSV format: #{e.message}" }
        raise ActiveRecord::Rollback
      end
    end

    {
      success: @imported > 0,
      imported: @imported,
      failed: @failed,
      errors: @errors
    }
  end

  private

    def import_row(row, row_number)
      begin
        name = parse_name(row["Name"])

        # Create or find locations and affiliations
        locations = parse_locations(row["Location"])
        affiliations = parse_affiliations(row["Affiliations"])

        person =
          Person.create!(
            first_name: name[:first_name],
            last_name: name[:last_name],
            species: row["Species"],
            gender: normalize_gender(row["Gender"]),
            weapon: row["Weapon"],
            vehicle: row["Vehicle"]
          )

        # Associate person with locations and affiliations using new associations
        person.locations = locations
        person.affiliations = affiliations

        @imported += 1
      rescue ActiveRecord::RecordInvalid => e
        @failed += 1
        @errors << { row: row_number, message: e.message }
      rescue => e
        @failed += 1
        @errors << { row: row_number, message: "Unexpected error: #{e.message}" }
      end
    end

    def parse_name(name_string)
      return { first_name: nil, last_name: nil } if name_string.blank?

      name_parts = name_string.to_s.split(" ", 2)
      first_name = format_name(name_parts[0])
      last_name = format_name(name_parts[1])

      { first_name: first_name, last_name: last_name }
    end

    def parse_locations(location_string)
      return [] if location_string.blank?

      location_string.split(", ").map do |location_name|
        Location.find_or_create_by!(name: format_name(location_name))
      end
    end

    def parse_affiliations(affiliation_string)
      return [] if affiliation_string.blank?

      affiliation_string.split(", ").map do |affiliation_name|
        Affiliation.find_or_create_by!(name: format_name(affiliation_name))
      end
    end

    def format_name(name)
      return nil if name.blank?

      name.strip.split("-").map(&:titleize).join("-")
    end

    def normalize_gender(gender)
      return nil if gender.blank?

      normalized = gender.to_s.strip.downcase

      case normalized
      when "male", "m"
        "Male"
      when "female", "f"
        "Female"
      else
        "Other"
      end
    end
end
