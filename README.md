# Application Starter

Go + Vue 3 前后端项目骨架。

## 目录结构

```text
backend/   Go API 服务、配置、数据库 migration 和 Swagger 文件
frontend/  Vue 3 + Vite 前端应用
```

## 环境要求

- Go 1.25 或更高版本
- Node.js 22 或更高版本
- npm
- Docker Desktop 或 Docker Engine，用于本地 PostgreSQL 和 Redis
- [golang-migrate](https://github.com/golang-migrate/migrate)，用于管理数据库 schema 版本

首次使用 migration 命令时安装 CLI：

```bash
make migrate-install
```

查看可用命令：

```bash
make help
```

## 快速启动

### 1. 初始化依赖服务

启动 PostgreSQL 和 Redis，创建数据库，并执行待应用的 migration：

```bash
make init
```

该命令会创建或复用以下本地容器：

```text
mypostgres  localhost:5432
myredis     localhost:6379
```

默认数据库名为 `application`。已经执行过的 migration 不会重复执行。

### 2. 启动后端

```bash
make backend-run
```

后端默认监听：

```text
http://127.0.0.1:8080
```

常用地址：

```text
http://127.0.0.1:8080/healthz              健康检查
http://127.0.0.1:8080/index                接口入口
http://127.0.0.1:8080/swagger/index.html   Swagger，仅 debug 模式开放
http://127.0.0.1:8080/metrics              Prometheus 指标
```

### 3. 启动前端

首次运行先安装依赖：

```bash
make frontend-install
```

启动开发服务器：

```bash
make frontend-run
```

浏览器访问：

```text
http://127.0.0.1:8081
```

## 默认账号

本地初始化脚本会创建两个开发账号：

```text
admin / 123456
demo  / 123456
```

这些账号只用于本地开发。部署到共享或生产环境前必须移除或替换。

## 配置

后端配置文件：

```text
backend/config/app.yaml
```

默认配置启用了 PostgreSQL、Redis、Docker 和 Kubernetes 能力。

- PostgreSQL 是后端启动的必要依赖。
- Redis 默认启用，可将 `redis.enable` 改为 `false` 关闭。
- Docker 不可用时，容器管理接口不可用。无需容器能力时可将 `docker.enable` 改为 `false`。
- Kubernetes 不可用时，相关接口会自动禁用。如需使用，请配置 `KUBECONFIG`。
- 数据库 schema 由 `backend/migrations/` 管理。`db.migrate` 默认关闭，避免 GORM 自动改表。
- `server.jwtSecret` 是开发占位值，部署前必须替换。
- OAuth 的 `clientId` 和 `clientSecret` 需要按部署环境配置。

前端开发配置：

```text
frontend/.env
frontend/.env.production
```

常用变量：

```text
APP_HOST     前端开发服务器监听地址
APP_PORT     前端开发服务器端口
APP_SERVER   后端 API 地址
APP_BASE     前端基础路径
```

## 测试与构建

后端：

```bash
make backend-test
make backend-build
```

编译产物：

```text
backend/bin/server
```

直接运行编译后的后端：

```bash
cd backend
./bin/server -config config/app.yaml
```

前端：

```bash
make frontend-build
```

构建产物：

```text
frontend/dist/
```

## 常用命令

| 命令 | 用途 |
| --- | --- |
| `make help` | 查看全部 Makefile 命令 |
| `make init` | 启动 PostgreSQL、Redis 并初始化数据库 |
| `make postgres` | 单独启动 PostgreSQL |
| `make db-create` | 创建本地 `application` 数据库 |
| `make db-migrate-up` | 执行全部待应用 migration |
| `make db-migrate-down` | 回滚最近一个 migration |
| `make db-migrate-version` | 查看当前 migration 版本 |
| `make db-migrate-create name=add_example` | 创建一对 migration 文件 |
| `make migrate-install` | 安装 `golang-migrate` CLI |
| `make redis` | 单独启动 Redis |
| `make exec-db` | 进入 PostgreSQL 命令行 |
| `make backend-run` | 启动后端开发服务 |
| `make backend-test` | 运行后端测试 |
| `make backend-build` | 编译 `backend/bin/server` |
| `make backend-clean` | 清理后端编译与覆盖率产物 |
| `make backend-fmt` | 格式化 Go 源码 |
| `make backend-swagger` | 使用 `swag` 刷新 Swagger 文件 |
| `make frontend-install` | 安装前端依赖 |
| `make frontend-run` | 启动前端开发服务 |
| `make frontend-build` | 构建前端生产资源 |

## 数据库 Migration

Migration 文件位于：

```text
backend/migrations/
```

文件按版本成对存在：

```text
000001_init_schema.up.sql
000001_init_schema.down.sql
```

创建新的 migration：

```bash
make db-migrate-create name=add_user_status
```

生成文件后，分别编写升级和回滚 SQL，再应用 migration：

```bash
make db-migrate-up
```

查看当前版本：

```bash
make db-migrate-version
```

回滚最近一次 migration：

```bash
make db-migrate-down
```

连接非默认数据库时覆盖 `DATABASE_URL`：

```bash
make db-migrate-up \
  DATABASE_URL='postgres://postgres:password@localhost:5432/application?sslmode=disable'
```

不要修改已经在共享环境执行过的 migration。表结构变化应通过新增 migration 提交。

## Mock 前端

不启动后端也可以运行前端 Mock 模式：

```bash
cd frontend
npm run mock
```

也可以构建并运行 Mock 镜像：

```bash
make docker-build-frontend-mock
make docker-run-frontend-mock
```

访问 `http://127.0.0.1:8081`。

## Docker 镜像

构建后端镜像：

```bash
make docker-build-backend
```

构建前端镜像：

```bash
make docker-build-frontend
```

`make docker-run-backend` 使用 host 网络和本机 Docker socket，适合 Linux
开发环境。Docker Desktop 环境的数据库访问方式不同，建议优先使用
`make backend-run` 在本机启动后端。

## 本地证书

需要 HTTPS 开发环境时生成本地证书：

```bash
make certs
```

证书会写入：

```text
backend/certs/
```

生成的证书和私钥不会提交到 Git。

## 常见问题

### 后端无法连接数据库

确认依赖容器已经运行：

```bash
docker ps
make init
```

### Redis 不可用

运行：

```bash
make redis
```

不需要 Redis 时，也可以在 `backend/config/app.yaml` 中设置：

```yaml
redis:
  enable: false
```

### Kubernetes 连接警告

本地没有 Kubernetes 集群时属于正常情况。相关接口会自动禁用。需要启用时设置：

```bash
export KUBECONFIG=~/.kube/config
```

### 清理后端编译产物

```bash
make backend-clean
```
