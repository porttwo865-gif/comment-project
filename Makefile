.PHONY: help init backend-build backend-run backend-test backend-clean backend-fmt backend-swagger frontend-install frontend-run frontend-build docker-build-backend docker-run-backend docker-build-frontend docker-build-frontend-mock docker-run-frontend-mock postgres redis exec-db certs

BACKEND_DIR := backend
FRONTEND_DIR := frontend

help: ## display available commands
	@awk 'BEGIN {FS = ":.*##"; printf "\nUsage:\n  make \033[36m<target>\033[0m\n"} /^[a-zA-Z_0-9-]+:.*?##/ { printf "  \033[36m%-28s\033[0m %s\n", $$1, $$2 }' $(MAKEFILE_LIST)

init: postgres redis ## initialize local postgres and redis containers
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

postgres: ## initialize postgres database
	@docker start mypostgres || docker run --name mypostgres -d -p 5432:5432 -e POSTGRES_PASSWORD=123456 postgres
	until docker exec mypostgres pg_isready -U postgres; do echo "wait postgres start"; sleep 1; done
	docker exec mypostgres psql -U postgres -tAc "SELECT 1 FROM pg_database WHERE datname = 'application'" | grep -q 1 || docker exec mypostgres psql -U postgres -c "CREATE DATABASE application"
	docker exec -i mypostgres psql -v ON_ERROR_STOP=1 -U postgres -d application < $(BACKEND_DIR)/scripts/db.sql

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
