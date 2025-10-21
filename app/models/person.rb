# frozen_string_literal: true

class Person < ApplicationRecord
  has_many :person_locations, dependent: :destroy
  has_many :locations, through: :person_locations
  has_many :person_affiliations, dependent: :destroy
  has_many :affiliations, through: :person_affiliations

  def location_names
    locations.map(&:name).join(", ")
  end

  def affiliation_names
    affiliations.map(&:name).join(", ")
  end

  def name
    "#{first_name} #{last_name}"
  end
end
