# frozen_string_literal: true

module Sortable
  extend ActiveSupport::Concern

  private

    def apply_sorting(collection)
      return collection unless params[:sortBy].present?

      field, direction = parse_sort_param(params[:sortBy])
      return collection unless allowed_sort_fields.include?(field)

      collection.order(field => direction)
    end

    def parse_sort_param(sort_param)
      if sort_param.start_with?("-")
        [ sort_param[1..], :desc ]
      else
        [ sort_param, :asc ]
      end
    end

    # Override this method in controllers to define allowed sort fields
    def allowed_sort_fields
      []
    end
end
