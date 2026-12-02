# 本地运行说明（Windows Docker Desktop）

本项目本地联调使用 Windows Docker Desktop 运行 MySQL 与 Redis，后端使用 `local` profile。

## 启动顺序

```powershell
# 1. 启动 MySQL / Redis（首次自动导入仓库 SQL）
Copy-Item .\YiSmartCloud-background\YiSmartCloud-admin\src\main\resources\application-local.yml.example `
  .\YiSmartCloud-background\YiSmartCloud-admin\src\main\resources\application-local.yml
# 编辑 application-local.yml，填写本机 MySQL / Redis 密码
.\scripts\start-local.ps1

# 2. 构建后端
cd .\YiSmartCloud-background
mvn -DskipTests package

# 3. 启动后端
java -jar .\YiSmartCloud-admin\target\YiSmartCloud-admin.jar --spring.profiles.active=local

# 4. 启动前端
cd ..\YiSmartCloud-front
npm run dev
```

访问地址：

- 管理端：http://127.0.0.1/
- 后端：http://127.0.0.1:8080/
- API 文档：http://127.0.0.1:8080/doc.html
- 管理员账号：`admin`

## 中间件

| 服务 | 容器 | 端口 | 数据卷 |
|------|------|------|--------|
| MySQL 8.4 | `yismart-mysql` | 3306 | `yismartcloud_yismart-mysql-data` |
| Redis 7 | `yismart-redis` | 6379 | `yismartcloud_yismart-redis-data` |

初始化脚本：

- `YiSmartCloud-background/sql/yismart_could.sql`
- `docker/mysql/init/99_local_repair.sql`

## 重置数据

```powershell
.\scripts\start-local.ps1 -Reset
```

该命令会删除容器与数据卷，并按仓库 SQL 重新初始化。

## 导入 mock 数据

业务演示数据位于 `YiSmartCloud-background/sql/mock/`。统一导入与校验使用：

```powershell
$env:MYSQL_PASSWORD=(docker exec yismart-mysql printenv MYSQL_PASSWORD).Trim()
cd .\YiSmartCloud-background
mvn -pl YiSmartCloud-admin -am -Dtest=MockDataImportTest -DfailIfNoTests=false test
```

脚本会先清理固定 `9xxxxx` ID 段的旧演示数据，再按模块导入老人、空间、护理配置、入住/账单/健康、系统和日志数据。详细规模见根目录 `README.md`。

## 停止

```powershell
.\scripts\stop-local.ps1

# 同时删除数据卷
.\scripts\stop-local.ps1 -RemoveVolumes
```

## 说明

- 本地配置模板位于 `YiSmartCloud-background/YiSmartCloud-admin/src/main/resources/application-local.yml.example`，复制为 `application-local.yml` 后填写本机密码；真实配置文件已被 `.gitignore` 忽略。
- AI（百度千帆）与微信小程序密钥默认留空；健康评估等依赖 AI 的功能需要自行设置 `QIANFAN_API_KEY`。
- 数据库、Redis、JWT 等默认值仅用于本机开发，生产环境必须通过环境变量覆盖。
