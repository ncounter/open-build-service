# Repository Agent Instructions

## Git Commit Disclosure
Per `CONTRIBUTING.md`, all AI-assisted commits must disclose generative AI usage using the `Assisted-by:` trailer in commit messages:

```
Assisted-by: opencode:gemini-3.6-flash
```

## Commit Message Format
Write commit messages in the [Conventional Commits](https://www.conventionalcommits.org/) format, for example `feat: add X` or `fix(scope): correct Y`. CI runs commitlint on every pull request commit.

## Mandatory Pre-Push Requirements
**ALWAYS** run the linter and relevant tests before pushing changes to production or submitting code.

1. **Run Linter (Mandatory)**:
   ```bash
   docker compose run --rm frontend bundle exec rake dev:lint:all
   ```

2. **Run Tests (Mandatory)**:
   Run relevant specs or test files for any changed features or bug fixes to verify work.

## Minimal Test Battery
Run the minimal test battery after any dependency change (Gemfile, `Gemfile.lock`, vendored gems, Perl modules, Docker images). Durations are rough CI estimates, not measured here.

- **Ruby (`src/api`)**: RSpec, `docker compose run --rm frontend bundle exec rspec` (tens of minutes for the full suite; CI shards it). Minitest, `docker compose run --rm frontend bundle exec rake test` (needs the backend packages installed once, see below). For a quick smoke run after a dependency bump, run a focused subset such as `bundle exec rspec spec/models`.
- **Perl backend (`src/backend`)**: `docker compose run --rm backend make -C src/backend test` (a few minutes).
- **Hermeticity exceptions**: the Ruby suites need Docker services (MariaDB, memcached, the backend) and use recorded VCR cassettes. They are an e2e/integration suite, not a network-free unit battery.
- **CI**: CircleCI runs RSpec, Minitest and the backend tests on every push and pull request, with no path filters.

## Testing Reference & Commands

> For instructions on running tests, debugging, and troubleshooting (mobile specs, VCR, etc.), see the
> [Development Environment Tips & Tricks Wiki](https://github.com/openSUSE/open-build-service/wiki/Development-Environment-Tips-&-Tricks#test-suites).
> For best practices, conventions, and guidelines on how to write tests, see [src/api/spec/README.md](https://github.com/openSUSE/open-build-service/blob/master/src/api/spec/README.md).

### Environment Setup
Requires Docker with the `docker compose` subcommand. From the repository root:
```bash
git submodule init && git submodule update   # backend submodule
rake docker:build                            # build the images
docker compose up                            # start the development environment (http://localhost:3000, Admin/opensuse)
docker compose down                          # stop it
```

### Database Prerequisites
Seed the test database if needed before running specs:
```bash
docker compose exec frontend bash -c "RAILS_ENV=test bundle exec rake db:seed"
```
To reset and re-seed:
```bash
docker compose exec frontend bash -c "RAILS_ENV=test bundle exec rake db:reset db:seed"
```

> Note: Use `docker compose exec frontend ...` when services are running, or `docker compose run --rm frontend ...` for a one-off container.

### Running RSpec

- **Run all specs**:
  ```bash
  docker compose run --rm frontend bundle exec rspec
  ```
- **Run a single spec file**:
  ```bash
  docker compose run --rm frontend bundle exec rspec <path_to_spec>
  ```

### Running Minitest

- **Install backend packages (once per environment)**:
  ```bash
  docker compose run --rm frontend bash -c "rake dev:minitest:install_backend"
  ```
- **Run all Minitests**:
  ```bash
  docker compose run --rm frontend bundle exec rake test
  ```
- **Run a single Minitest file**:
  ```bash
  docker compose run --rm frontend bundle exec ruby <path_to_test>
  ```
