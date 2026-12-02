# 本地 Docker 运行环境补齐

## 变更目标

- 使用 Windows Docker Desktop 提供本地 MySQL 与 Redis。
- 让仓库从零启动时自动完成数据库初始化。
- 保持业务代码不变，仅补充本地运行配置与脚本。

## 主要变更

- 新增 `docker-compose.local.yml`：MySQL 8.4、Redis 7，含健康检查与持久化数据卷。
- 新增 `docker/mysql/init/99_local_repair.sql`：补齐主快照缺少的 `family_elder_binding`、`member_service_order` 表，以及 `elder_info` 审计字段。
- 新增 `YiSmartCloud-admin/src/main/resources/application-local.yml`：本地数据源、Redis、JWT、上传目录配置。
- 新增 `scripts/start-local.ps1`、`scripts/stop-local.ps1`：启动、重置、停止中间件。
- 新增 `docs/local-runtime.md`：本地启动顺序、端口与重置方式。

## 影响范围

- 仅影响本地开发环境，不修改生产配置与业务逻辑。
- Compose 直接挂载仓库 SQL 快照，不生成副本。

## 验证

- `docker compose -f docker-compose.local.yml config --quiet` 通过。
- MySQL 容器健康，数据库 39 张表、186 条菜单，管理员账号可用。
- Redis 返回 `PONG`。
- 后端 `--spring.profiles.active=local` 启动成功，8080 监听正常。
- 前端 Vite 80 端口启动成功，`/dev-api` 代理正常。
- 通过前端代理登录返回 200，`getInfo`、`getRouters`、`serve/room/list`、`serve/checkIn/list` 等接口均返回 200。
