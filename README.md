# Rails Repro Docker Boilerplate

A tiny, repeatable Docker environment for **reproducing Rails issues & PRs** quickly.

## Quickstart

```bash
# 1) Build the image
make build

# 2) Create a minimal NO-DB app (Turbo-only repros)
make new NAME=frame-demo

# 3) Start the server for that app
make server NAME=frame-demo
# Visit http://localhost:3000
```

Place your minimal repro code under `apps/<NAME>/` (controllers, views, models).

### When you need a DB
```bash
# Create a Postgres-backed app
make new-pg NAME=db-demo

# Run it
make server NAME=db-demo
```

## Why this setup?
- **Debian slim** base avoids common Alpine build issues.
- **No JS by default** (`--skip-javascript`) + manual `turbo-rails` install keeps Turbo-focused repros simple.
- **Postgres ready** if needed (`make new-pg`).
- **Isolated apps** under `apps/` so you can keep multiple parallel repros.
- **Bundler cache** on a Docker volume for speed.

## Common tips
- Rails version is installed in the image (see Dockerfile). Adjust if you need a different version.
- To add Stimulus or JS bundling, run inside the app folder:
  ```bash
  bin/rails stimulus:install
  bin/rails javascript:install:esbuild   # or :vite
  ```
- If port 3000 is busy on host, change the mapping in `docker-compose.yml`.

## Using Rails 8

To use Rails 8, update the Dockerfile to install the Rails 8 series:

```dockerfile
# Install Rails 8
RUN gem install rails -v '~> 8.0'
```

### Key changes in Rails 8

- **Kamal deployment**: Rails 8 includes Kamal by default for deployment
- **Solid Queue**: New default Active Job backend option
- **Solid Cache**: New caching store option
- **Solid Cable**: New Action Cable backend option
- **Propshaft**: New default asset pipeline (replaces Sprockets)

### Creating new apps with Rails 8

```bash
# Skip Solid* gems if not needed
make exec CMD="rails new apps/my-app --skip-solid"

# Use traditional asset pipeline
make exec CMD="rails new apps/my-app --asset-pipeline=sprockets"
```

### Upgrading existing apps to Rails 8

1. Update Rails version in Gemfile
2. Run `bundle update rails`
3. Run `bin/rails app:update` to update configuration files
4. Check the upgrade guide for incompatibilities: https://guides.rubyonrails.org/upgrading_ruby_on_rails.html
