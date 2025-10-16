# README

## Development Journey

```bash
brew install rbenv

rbenv install -l | grep -v - | tail -1
rbenv install 3.4.5

gem install bundle
gem install rails

rails new cohabit-api --api -d postgresql

rails db:create

rails g model Person first_name:string! last_name:string gender:string! weapon:string vehicle:string species:string!
rails db:migrate

rails g model Location name:string!
rails g model Affiliation name:string!
```