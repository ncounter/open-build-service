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
Run the minimal test battery after any dependency change (Gemfile, `Gemfile.lock`, vendored gems, Perl modules, Docker images). Durations are measured; CI runs the same commands (`.github/workflows/test-battery.yml`).

- **Ruby (`src/api`)**: RSpec without browser (`spec/features`) and data-migration (`spec/db`) specs, about 5,500 examples, 56% or more line coverage. Needs only the `db` service, no backend, no network (WebMock blocks it; recorded VCR cassettes replace backend answers).
  ```bash
  docker compose up -d db
  docker compose run --no-deps --rm frontend bash -c "bundle exec rake dev:prepare db:setup RAILS_ENV=test FORCE_EXAMPLE_FILES=1"
  docker compose run --no-deps --rm frontend bundle exec rspec spec/controllers spec/models spec/requests spec/helpers spec/components spec/policies spec/services spec/queries spec/jobs spec/lib spec/mailers spec/mixins spec/validators spec/routing spec/views
  ```
  About 20 minutes on one machine; CI splits it into two parallel shards (`spec/controllers`, and the rest) of about 10 minutes each. For a quick smoke run after a bump, run a subset such as `spec/models` (about 5 minutes).
- **Perl backend (`src/backend`)**: `docker compose run --no-deps --rm backend make -C src/backend test` (under 1 minute, needs the `src/backend/build` submodule).
- **Hermeticity exceptions**: a container runtime (Docker with MariaDB) is required. Gems that are not exercised by the battery: `bunny` (needs RabbitMQ, replaced by `bunny-mock`), `chartkick` and `flot-rails` (JavaScript assets only), the asset pipeline gems, and the production-only gems (`daemons`, `dalli`, `clockwork`, `lograge`, `highline`).
- **Skips**: 17 examples are marked pending/skipped upstream; they are not battery regressions.
- **CI**: GitHub Actions runs the battery on every pull request and push to `master`, with no path filters. The other checks run in their own workflows: `lint.yml`, `minitest.yml`, `spider.yml` and `migrations.yml` (only when `src/api/db` changes). The browser feature tests (`features.yml`) run when views, assets or JavaScript change, when a PR has the `run-features` label, nightly and on demand.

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
