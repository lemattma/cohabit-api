# README

## Development Journey

```bash
brew install rbenv

rbenv install -l | grep -v - | tail -1
rbenv install 3.4.5

gem install bundle
gem install rails

rails new cohabit-api --api -d postgresql

rails g model Person first_name:string! last_name:string gender:string! weapon:string vehicle:string species:string!

rails db:create
rails db:migrate
```