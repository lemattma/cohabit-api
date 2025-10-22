# README

## Development Journey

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
