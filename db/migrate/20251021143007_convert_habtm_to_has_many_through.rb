# frozen_string_literal: true

class ConvertHabtmToHasManyThrough < ActiveRecord::Migration[8.0]
  def up
    # Create new join tables with timestamps
    create_table :person_locations do |t|
      t.references :person, null: false, foreign_key: true
      t.references :location, null: false, foreign_key: true
      t.timestamps
    end

    create_table :person_affiliations do |t|
      t.references :person, null: false, foreign_key: true
      t.references :affiliation, null: false, foreign_key: true
      t.timestamps
    end

    # Add unique indexes
    add_index :person_locations, [:person_id, :location_id], unique: true
    add_index :person_affiliations, [:person_id, :affiliation_id], unique: true

    # Migrate data from old HABTM tables to new join tables
    execute <<-SQL
      INSERT INTO person_locations (person_id, location_id, created_at, updated_at)
      SELECT person_id, location_id, NOW(), NOW()
      FROM locations_people;
    SQL

    execute <<-SQL
      INSERT INTO person_affiliations (person_id, affiliation_id, created_at, updated_at)
      SELECT person_id, affiliation_id, NOW(), NOW()
      FROM affiliations_people;
    SQL

    # Drop old HABTM tables
    drop_table :locations_people
    drop_table :affiliations_people
  end

  def down
    # Recreate HABTM tables
    create_table :locations_people, id: false do |t|
      t.bigint "person_id", null: false
      t.bigint "location_id", null: false
    end

    create_table :affiliations_people, id: false do |t|
      t.bigint "person_id", null: false
      t.bigint "affiliation_id", null: false
    end

    # Add indexes and foreign keys
    add_index :locations_people, [:person_id, :location_id], unique: true
    add_index :affiliations_people, [:person_id, :affiliation_id], unique: true
    add_foreign_key :locations_people, :locations
    add_foreign_key :locations_people, :people
    add_foreign_key :affiliations_people, :affiliations
    add_foreign_key :affiliations_people, :people

    # Migrate data back
    execute <<-SQL
      INSERT INTO locations_people (person_id, location_id)
      SELECT person_id, location_id
      FROM person_locations;
    SQL

    execute <<-SQL
      INSERT INTO affiliations_people (person_id, affiliation_id)
      SELECT person_id, affiliation_id
      FROM person_affiliations;
    SQL

    # Drop new join tables
    drop_table :person_locations
    drop_table :person_affiliations
  end
end
