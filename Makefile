# rails-repro-docker / Makefile

.PHONY: build up bash new new-pg server clean compose

build:
	docker compose build

up:
	docker compose up -d app

bash:
	docker compose run --rm --service-ports app bash

# Create a new NO-DB minimal app (good for Turbo-only repros)
# Usage: make new NAME=frame-demo
new:
	@test -n "$(NAME)" || (echo "Usage: make new NAME=myapp" && exit 1)
	docker compose run --rm app bash -lc "set -e; \
\
  rails new apps/$(NAME) --skip-active-record --skip-hotwire --skip-javascript; \
\
  cd apps/$(NAME); \
\
  bundle add turbo-rails; \
\
  bin/rails turbo:install; \
\
  sed -i.bak 's/0\.0\.0\.0/0.0.0.0/' config/puma.rb || true; \
\
  echo 'done'"
	@echo "\nApp created at apps/$(NAME). Place your repro code there (controllers/views/models)."

# Create a Postgres-backed app (when the issue requires ActiveRecord)
# Usage: make new-pg NAME=db-demo
new-pg:
	@test -n "$(NAME)" || (echo "Usage: make new-pg NAME=myapp" && exit 1)
	docker compose up -d db
	docker compose run --rm app bash -lc "set -e; \
\
  rails new apps/$(NAME) -d postgresql --skip-hotwire --skip-javascript; \
\
  cd apps/$(NAME); \
\
  bundle add turbo-rails; \
\
  bin/rails turbo:install; \
\
  sed -i.bak 's/0\.0\.0\.0/0.0.0.0/' config/puma.rb || true; \
\
  sed -i.bak 's/username: .*/username: postgres/' config/database.yml; \
\
  sed -i.bak 's/password: .*/password: postgres/' config/database.yml; \
\
  sed -i.bak 's/host: .*/host: db/' config/database.yml; \
\
  bin/rails db:create; \
\
  echo 'done'"
	@echo "\nDB app created at apps/$(NAME)."

# Run a server for a given app name: make server NAME=frame-demo
server:
	@test -n "$(NAME)" || (echo "Usage: make server NAME=myapp" && exit 1)
	docker compose run --rm --service-ports -p 3000:3000 app bash -lc "cd apps/$(NAME) && bin/rails s -b 0.0.0.0"

# Convenience: docker compose
compose:
	docker compose ps

clean:
	docker compose down -v
	rm -rf apps/* 2>/dev/null || true
