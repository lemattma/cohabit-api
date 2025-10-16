class AddIndexToPeople < ActiveRecord::Migration[8.0]
  def change
    add_index :people, [:first_name, :last_name], name: :people_search_index
  end
end
