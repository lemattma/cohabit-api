class PeopleController < ApplicationController
  def index
    people = Person.includes(:locations, :affiliations)

    render json:
             people.as_json(
               except: %i[id created_at updated_at],
               methods: %i[location_names affiliation_names]
             )
  end
end
