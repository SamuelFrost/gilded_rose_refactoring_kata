# Gilded Rose starting position in Ruby

## prerequisites

### Containerized requirements (preferred)
- Docker

note: commands assume you are in the root directory of the project.

## Quick start

Run the tests in the container:
```bash
docker compose run --rm gilded-rose-ruby bundle exec rspec gilded_rose_spec.rb
```
Run the main process in the container:
```bash
docker compose up
```


### To update Gems, run:
Note: It is recommended to add the developer id from `id -u` to your .env file to avoid having to run the command with `DEVELOPER_UID=$(id -u)` every time and avoid any unexpected permission issues.
```bash
DEVELOPER_UID=$(id -u) docker compose run --rm  gilded-rose-ruby bundle install
```

## Local usage (simple setup only, not viable for any sort of long term development)

### Prerequisites
- Ruby (most recent versions will work, but preferred to match the container version: 3.4.9)
- RSpec (run `gem install rspec` to install)

### To run the main process, run:
```bash
ruby ruby/gilded_rose.rb
```

### To run the tests, run:
```bash
rspec ruby/gilded_rose_spec.rb
```