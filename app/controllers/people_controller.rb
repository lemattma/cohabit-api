class PeopleController < ApplicationController
  def index
    pagy, people = pagy(Person.includes(:locations, :affiliations))

    # Get paginated people
    render json: {
      data: people.as_json(
        except: %i[id created_at updated_at],
        methods: %i[location_names affiliation_names]
      ),
      pagination: pagy.vars
    }
  end
end
