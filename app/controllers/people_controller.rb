# frozen_string_literal: true

class PeopleController < ApplicationController
  include Sortable

  def index
    pagy, people = pagy(apply_sorting(Person.includes(:locations, :affiliations)))

    # Get paginated people
    render json: {
      data: people.as_json(
        except: %i[id created_at updated_at],
        methods: %i[location_names affiliation_names]
      ),
      pagination: pagy.vars
    }
  end

  private

    def allowed_sort_fields
      %w[first_name last_name species gender weapon vehicle]
    end
end
