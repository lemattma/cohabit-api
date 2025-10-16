class AddJoinTables < ActiveRecord::Migration[8.0]
  def change
    create_join_table :people, :affiliations do |t|
      t.index [:person_id, :affiliation_id]

      t.foreign_key :people, column: :person_id
      t.foreign_key :affiliations, column: :affiliation_id
    end

    create_join_table :people, :locations do |t|
      t.index [:person_id, :location_id]

      t.foreign_key :people, column: :person_id
      t.foreign_key :locations, column: :location_id
    end
  end
end
