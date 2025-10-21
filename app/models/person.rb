class Person < ApplicationRecord
  has_and_belongs_to_many :locations
  has_and_belongs_to_many :affiliations

  def location_names
    locations.pluck(:name).join(", ")
  end

  def affiliation_names
    affiliations.pluck(:name).join(", ")
  end

  def name
    "#{first_name} #{last_name}"
  end
end
