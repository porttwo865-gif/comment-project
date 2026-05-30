# Frontend

Vue 3 + Vite 前端应用。

## 开发模式

```bash
npm ci
npm run dev
```

默认地址：

```text
http://127.0.0.1:8081
```

## Mock 模式

无需启动后端：

```bash
npm run mock
```

## 生产构建

```bash
npm run build
```

构建产物位于 `dist/`。

## 环境变量

配置文件为 `.env` 和 `.env.production`：

```text
APP_HOST     开发服务器监听地址
APP_PORT     开发服务器端口
APP_SERVER   后端 API 地址
APP_BASE     前端基础路径
```
