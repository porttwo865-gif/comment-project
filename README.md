# Application Starter

Go and Vue application starter based on the Weave project structure.

## Structure

```text
backend/   Go API server, configuration, database scripts, and Swagger files
frontend/  Vue 3 frontend application
```

## Requirements

- Go 1.25 or later
- Node.js 22 or later
- Docker, when using the local PostgreSQL and Redis helpers

## Backend

Initialize local PostgreSQL and Redis containers:

```bash
make init
```

Run tests and start the API server:

```bash
make backend-test
make backend-run
```

The default API address is `http://localhost:8080`. Swagger is available at
`http://localhost:8080/swagger/index.html`.

## Frontend

Install dependencies and start the development server:

```bash
make frontend-install
make frontend-run
```

The default frontend address is `http://127.0.0.1:8081`.

Build production assets:

```bash
make frontend-build
```

## Development Configuration

Local defaults live in [`backend/config/app.yaml`](backend/config/app.yaml).
They include development-only database, Redis, and JWT values. Replace them
before deploying to a shared or production environment.

Generate local TLS certificates when needed:

```bash
make certs
```

Generated certificate files are intentionally excluded from Git.
