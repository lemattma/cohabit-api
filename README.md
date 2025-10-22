# Starwarshouse API

This API allows you to import and list the characters from the Star Wars universe.

## Endpoints

|Method | Endpoint | Description |
|-------|----------|-------------|
|GET | /people | List all people |
|GET | /people?page=1&per=10 | List people with pagination |
|GET | /people?sortBy=first_name | List people sorted by first name |
|GET | /people?sortBy=-first_name | List people sorted by first name descending |
|POST | /import_csv | Import CSV file |

## File structure

The main project files are:

```
├── app
│   ├── controllers
│   │   ├── concerns
│   │   │   └── sortable.rb
│   │   ├── application_controller.rb
│   │   ├── people_controller.rb
│   │   └── import_csv_controller.rb
│   ├── models
│   │   ├── affiliation.rb
│   │   ├── location.rb
│   │   ├── person_affiliation.rb
│   │   ├── person_location.rb
│   │   └── person.rb
│   ├── services
│   │   └── csv_importer_service.rb
├── spec
│   ├── requests
│   │   └── people_spec.rb
│   └── services
│       └── csv_importer_service_spec.rb
```

## Setup Instructions

```bash
# Install rbenv + ruby
brew install rbenv
rbenv install $(cat .ruby-version)

# Install dependencies
gem install bundler
bundle install

# Start the database in detached mode
docker compose up -d
# If you need to stop the database:
docker compose down

# Setup the database
bin/rails db:create
bin/rails db:migrate

# or, all in one with db:prepare (db:create, db:migrate, db:seed)
bin/rails db:prepare

# Start the development server (http://localhost:3000)
bin/rails server

# Open the Rails console
bin/rails console
```

## Reset environment

In case you need to reset the environment to a clean state, follow these steps:

```bash
# Stop the docker compose services
docker compose down

# Remove all gems
gem list --no-versions | xargs gem uninstall -aIx

# Remove the Ruby version
rbenv uninstall $(cat .ruby-version)

# Remove the database local volume
rm -rf db-data
```

## Useful Commands

```bash
# Run all tests
bundle exec rspec

# Run a specific test file
bundle exec rspec spec/models/person_test.rb

# Run a specific test by line number
bundle exec rspec spec/models/person_test.rb:10

# Run RuboCop linter
bin/rubocop
bin/rubocop -a # Auto-fix

# Reset database (drop, create, migrate, seed)
bin/rails db:reset

# Rollback last migration
bin/rails db:rollback

# Check migration status
bin/rails db:migrate:status
```

## Development Journey

The following is a brief history of the development journey. This is not intended to be a comprehensive step-by-step guide to replicate the project, but rather documenting some initial commands and considerations.

```bash
brew install rbenv

rbenv install -l | grep -v - | tail -1
rbenv install 3.4.5
## This is fine but then you need:
rbenv global 3.4.5
rbenv rehash

gem install bundler
## bundle is not the gem — it should be: bundler

gem install rails

rails new cohabit-api --api -d postgresql

rails db:create

## now switch folders
cd cohabit-api
bin/rails db:create

## Rails model generator does not accept ! as a modifier. string! is invalid
rails g model Person first_name:string last_name:string gender:string weapon:string vehicle:string species:string

## now update the migration file to add null: false where appropriate
rails db:migrate

## Same problem here. string! is invalid
rails g model Location name:string
rails g model Affiliation name:string
```
