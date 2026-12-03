# CLAUDE.md

FrOData is an OData v4 client gem. This is Maestro-App's fork (from `mjfrey/frodata`, originally `mhs/frodata`); the default and only maintained branch is `ruby3`.

We maintain this fork on purpose (DEV-16411). Upstream `mhs/frodata@ruby3` still calls the private `RackBuilder#adapter_set?` (gone in faraday 2.15) and lacks the `next_page` pagination fix and nil-safe Float/Integer setters that Maestro's imports rely on. Don't point Maestro back at upstream without checking those.

## Who depends on it

Maestro's iLevel OData imports (`app/services/odata_service.rb`) load it from the Gemfile as `git: 'https://github.com/Maestro-App/frodata.git', branch: 'ruby3'`, locked to a commit in Maestro's `Gemfile.lock`. A merge here changes nothing in Maestro until Maestro runs `bundle lock --update frodata` and ships that.

Maestro uses `Service.new` (with a connection block), `service[...]`, `query.select/where`, and reads values with `entity['Name']`. It doesn't use `expand` or write entities.

## Running tests

```bash
bundle install
bundle exec rspec
FARADAY_VERSION="~> 2.13.1" bundle update faraday && bundle exec rspec   # the gemspec's faraday floor
```

CI (`.github/workflows/test.yml`) runs the suite on Ruby 3.4 against both ends of the gemspec's faraday range, on every PR, on pushes to `ruby3`, and weekly (Mondays 09:00 UTC) to catch new faraday releases. Dependabot (`.github/dependabot.yml`) opens a PR when a dependency moves outside the gemspec range. Keep CI green on both ends before merging.

## Rules

- **Only public Faraday API.** The gemspec allows `faraday >= 2.13.1, < 3`. Faraday 2.15 removed the private `RackBuilder#adapter_set?` this gem used to call, which broke Maestro. If you widen the range, add the new end to the CI matrix.
- **Declare stdlib gems Ruby moved out of default gems** (e.g. `bigdecimal`) in the gemspec; Maestro's bundle can hide a missing one.
- **VCR cassettes are fixtures.** Specs replay `spec/fixtures/vcr_cassettes`. Locally an unmatched request is recorded against the live demo service (`record: :new_episodes`); in CI (`CI=true`) it fails. Don't commit re-recorded cassettes unless the change is intended, and check `git status` after running specs.
- **A behavior change needs a spec** that fails without it. URL building (`Query#find`, `Service::Request`) and property typecasting (`lib/frodata/properties`) are what Maestro relies on most.

## Releasing a change to Maestro

1. Merge to `ruby3` with CI green.
2. In Maestro: `bundle lock --update frodata`, then run the specs that reference `OdataService`, FrOData or Faraday, and open a PR.
