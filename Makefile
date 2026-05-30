.PHONY: help init backend-build backend-run backend-test backend-clean backend-fmt backend-swagger frontend-install frontend-run frontend-build migrate-install db-create db-migrate-up db-migrate-down db-migrate-version db-migrate-create docker-build-backend docker-run-backend docker-build-frontend docker-build-frontend-mock docker-run-frontend-mock postgres redis exec-db certs

BACKEND_DIR := backend
FRONTEND_DIR := frontend
DATABASE_URL ?= postgres://postgres:123456@localhost:5432/application?sslmode=disable
MIGRATIONS_DIR := $(BACKEND_DIR)/migrations
MIGRATE ?= migrate

help: ## display available commands
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-28s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

init: postgres redis db-migrate-up ## initialize local services and apply database migrations
	git config core.hooksPath .githooks

backend-build: ## build backend server
	cd $(BACKEND_DIR) && go build -o bin/server main.go

backend-run: ## run backend server
	cd $(BACKEND_DIR) && go run main.go

backend-test: ## run backend tests
	cd $(BACKEND_DIR) && go test ./...

backend-clean: ## remove backend build and coverage output
	rm -rf $(BACKEND_DIR)/bin $(BACKEND_DIR)/cover.out $(BACKEND_DIR)/coverage.txt

backend-fmt: ## format backend Go code
	cd $(BACKEND_DIR) && gofmt -s -w $$(find . -name '*.go' -type f -not -path './vendor/*')

backend-swagger: ## regenerate Swagger files
	cd $(BACKEND_DIR) && swag init

frontend-install: ## install frontend dependencies
	cd $(FRONTEND_DIR) && npm ci

frontend-run: ## run frontend development server
	cd $(FRONTEND_DIR) && npm run dev

frontend-build: ## build frontend assets
	cd $(FRONTEND_DIR) && npm run build

postgres: ## start local postgres container
	@docker start mypostgres || docker run --name mypostgres -d -p 5432:5432 -e POSTGRES_PASSWORD=123456 postgres
	until docker exec mypostgres pg_isready -U postgres; do echo "wait postgres start"; sleep 1; done

db-create: postgres ## create the local application database when missing
	docker exec mypostgres psql -U postgres -tAc "SELECT 1 FROM pg_database WHERE datname = 'application'" | grep -q 1 || docker exec mypostgres psql -U postgres -c "CREATE DATABASE application"

migrate-install: ## install golang-migrate CLI with postgres support
	go install -tags postgres github.com/golang-migrate/migrate/v4/cmd/migrate@latest

db-migrate-up: db-create ## apply pending database migrations
	@command -v $(MIGRATE) >/dev/null || (echo "migrate CLI not found; run: make migrate-install" && exit 1)
	$(MIGRATE) -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" up

db-migrate-down: ## roll back the latest database migration
	@command -v $(MIGRATE) >/dev/null || (echo "migrate CLI not found; run: make migrate-install" && exit 1)
	$(MIGRATE) -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" down 1

db-migrate-version: ## show the current database migration version
	@command -v $(MIGRATE) >/dev/null || (echo "migrate CLI not found; run: make migrate-install" && exit 1)
	$(MIGRATE) -path $(MIGRATIONS_DIR) -database "$(DATABASE_URL)" version

db-migrate-create: ## create a migration pair: make db-migrate-create name=add_example
	@test -n "$(name)" || (echo "name is required; example: make db-migrate-create name=add_example" && exit 1)
	@command -v $(MIGRATE) >/dev/null || (echo "migrate CLI not found; run: make migrate-install" && exit 1)
	$(MIGRATE) create -ext sql -dir $(MIGRATIONS_DIR) -seq $(name)

exec-db: ## open postgres shell
	docker exec -it mypostgres psql -d application -U postgres

redis: ## initialize redis
	@docker start myredis || docker run --name myredis -d -p 6379:6379 redis --appendonly yes --requirepass 123456

certs: ## generate local development certificates
	cd $(BACKEND_DIR) && ./scripts/cert.sh

BACKEND_IMG := application-backend
docker-build-backend: ## build backend image
	docker build -t $(BACKEND_IMG) $(BACKEND_DIR)

docker-run-backend: ## run backend image
	docker run --network host -v $(CURDIR)/$(BACKEND_DIR)/config:/config -v /var/run/docker.sock:/var/run/docker.sock $(BACKEND_IMG) -config /config/app.yaml

FRONTEND_IMG := application-frontend
docker-build-frontend: ## build frontend image
	docker build --build-arg BUILD_OPTS=build -t $(FRONTEND_IMG) $(FRONTEND_DIR)

MOCK_FRONTEND_IMG := application-frontend:mock
docker-build-frontend-mock: ## build mock frontend image
	docker build --build-arg BUILD_OPTS=build-with-mock -t $(MOCK_FRONTEND_IMG) $(FRONTEND_DIR)

docker-run-frontend-mock: ## run mock frontend image
	docker run --rm -p 8081:80 $(MOCK_FRONTEND_IMG)
