<p align="center">
  <img src="./assets/readme/logo.png" alt="颐智云 YiSmartCloud" width="520" />
</p>

# 颐智云（YiSmartCloud）

> 面向养老机构的智慧养老管理平台：以老人档案、入住、床位、护理、合同、账单、健康评估和家属服务为主线，提供管理端与家属端两套触点。

<p>
  <img alt="Java" src="https://img.shields.io/badge/Java-11-007396?logo=openjdk&logoColor=white" />
  <img alt="Spring Boot" src="https://img.shields.io/badge/Spring%20Boot-2.5.15-6DB33F?logo=springboot&logoColor=white" />
  <img alt="Vue" src="https://img.shields.io/badge/Vue-3.4.31-42b883?logo=vuedotjs&logoColor=white" />
  <img alt="Vite" src="https://img.shields.io/badge/Vite-5.3.2-646CFF?logo=vite&logoColor=white" />
  <img alt="Element Plus" src="https://img.shields.io/badge/Element%20Plus-2.7.6-409EFF?logo=element&logoColor=white" />
  <img alt="MySQL" src="https://img.shields.io/badge/MySQL-8.4-4479A1?logo=mysql&logoColor=white" />
  <img alt="Redis" src="https://img.shields.io/badge/Redis-7-DC382D?logo=redis&logoColor=white" />
  <img alt="License" src="https://img.shields.io/badge/license-MIT-blue.svg" />
</p>

## 项目简介

YiSmartCloud 基于若依 RuoYi-Vue 3.8.9 进行业务化扩展，后端为 Spring Boot 多模块工程，管理端为 Vue 3 + Vite + Element Plus。系统围绕养老服务机构的日常运营场景，覆盖从入住接待、资源分配、照护计划、费用结算到健康随访的完整链路。

当前仓库同时包含：

- `YiSmartCloud-front/`：PC 管理端，开发环境由 Vite 代理 `/dev-api` 到后端 `8080`。
- `YiSmartCloud-background/`：Spring Boot 多模块后端，启动模块为 `YiSmartCloud-admin`。
- `YiSmartCloud-member-uniapp/`：家属端 UniApp 源码，支持 H5 与微信小程序构建。
- `YiSmartCloud-background/sql/mock/`：按业务模块拆分的可重复导入 mock 数据。

> 本文截图来自本机真实运行的管理端与数据库，截图时已导入 mock 数据。截图采集于 2026-12-02，视口为 1600 × 1000。

## 界面预览

### 登录与首页

<table>
<tr>
<td width="50%"><img src="./assets/readme/screenshots/login.png" alt="颐智云登录页" /></td>
<td width="50%"><img src="./assets/readme/screenshots/dashboard.png" alt="颐智云数据看板" /></td>
</tr>
<tr>
<td align="center">登录页：保留图形验证码与记住密码能力</td>
<td align="center">首页：老人、床位、服务、员工、收入与趋势图</td>
</tr>
</table>

### 护理服务

<table>
<tr>
<td width="50%"><img src="./assets/readme/screenshots/project.png" alt="护理项目管理" /></td>
<td width="50%"><img src="./assets/readme/screenshots/plan.png" alt="护理计划管理" /></td>
</tr>
<tr>
<td align="center">护理项目：项目名称、价格、单位与护理要求</td>
<td align="center">护理计划：计划与项目关联的执行时间、周期和频次</td>
</tr>
<tr>
<td><img src="./assets/readme/screenshots/level.png" alt="护理等级管理" /></td>
<td><img src="./assets/readme/screenshots/elder-info.png" alt="在院老人档案" /></td>
</tr>
<tr>
<td align="center">护理等级：等级、护理计划、月度费用和说明</td>
<td align="center">在院老人档案：身份、联系方式、健康摘要与在院状态</td>
</tr>
</table>

### 楼层、房型与床位

<table>
<tr>
<td width="50%"><img src="./assets/readme/screenshots/floor.png" alt="楼层管理" /></td>
<td width="50%"><img src="./assets/readme/screenshots/room.png" alt="房型设置" /></td>
</tr>
<tr>
<td align="center">楼层管理：楼层编号、名称、排序与启用状态</td>
<td align="center">房型设置：房型、楼层、床位费用与房间介绍</td>
</tr>
<tr>
<td colspan="2"><img src="./assets/readme/screenshots/bed.png" alt="床位预览" /></td>
</tr>
<tr>
<td colspan="2" align="center">床位预览：按房间聚合展示空闲、入住、请假状态，可切换“全部床位”核对资源</td>
</tr>
</table>

### 入住、合同与费用

<table>
<tr>
<td width="50%"><img src="./assets/readme/screenshots/checkin.png" alt="入住办理" /></td>
<td width="50%"><img src="./assets/readme/screenshots/checkin-config.png" alt="入住配置" /></td>
</tr>
<tr>
<td align="center">入住办理：老人、床位、护理等级与入住期限</td>
<td align="center">入住配置：押金、护理费、床位费、医保与补贴</td>
</tr>
<tr>
<td><img src="./assets/readme/screenshots/contract.png" alt="合同管理" /></td>
<td><img src="./assets/readme/screenshots/bill.png" alt="费用账单明细" /></td>
</tr>
<tr>
<td align="center">合同管理：合同编号、协议、签约与终止信息</td>
<td align="center">费用明细：按老人、月份、费用类型和支付状态筛选</td>
</tr>
</table>

### 来访、预约与健康评估

<table>
<tr>
<td width="50%"><img src="./assets/readme/screenshots/visit.png" alt="访客预约记录" /></td>
<td width="50%"><img src="./assets/readme/screenshots/assessment.png" alt="健康评估" /></td>
</tr>
<tr>
<td align="center">访客记录：来访人、预计到访时间、事由与审批状态</td>
<td align="center">健康评估：上传体检报告后异步分析，列表显示分析状态</td>
</tr>
</table>

### 健康评估详情

<p align="center">
  <img src="./assets/readme/screenshots/assessment-detail.png" alt="健康评估详情" width="920" />
</p>

健康评估详情展示体检总结、健康评分、风险等级、AI 系统分值雷达图、异常分析与办理入住入口。

### 系统管理

<table>
<tr>
<td width="50%"><img src="./assets/readme/screenshots/user.png" alt="用户管理" /></td>
<td width="50%"><img src="./assets/readme/screenshots/role.png" alt="角色管理" /></td>
</tr>
<tr>
<td align="center">用户管理</td>
<td align="center">角色管理</td>
</tr>
<tr>
<td><img src="./assets/readme/screenshots/menu.png" alt="菜单管理" /></td>
<td><img src="./assets/readme/screenshots/notice.png" alt="通知公告" /></td>
</tr>
<tr>
<td align="center">菜单与按钮权限</td>
<td align="center">通知公告</td>
</tr>
<tr>
<td colspan="2"><img src="./assets/readme/screenshots/job.png" alt="定时任务" /></td>
</tr>
<tr>
<td colspan="2" align="center">定时任务：调度配置与执行日志</td>
</tr>
</table>

## 技术栈

| 层级 | 技术 |
|---|---|
| 后端 | Java 11、Spring Boot 2.5.15、Spring Security、JWT + Redis、MyBatis-Plus 3.5.2、PageHelper 1.4.7 |
| 数据与缓存 | MySQL 8.4、Redis 7、Druid 1.2.23 |
| 接口文档 | Knife4j 3.0.3 + Swagger 2 注解，启动后访问 `/doc.html` |
| 管理端 | Vue 3.4.31、Vite 5.3.2、Vue Router 4.4.0、Pinia 2.1.7、Element Plus 2.7.6、ECharts 5.5.1 |
| 家属端 | UniApp 3、Vue 3、Vite 5，支持 H5 与微信小程序 |
| 辅助能力 | Apache POI、Velocity、Kaptcha、OSHI、Fastjson2 |

## 业务模块

| 模块 | 主要能力 | 管理端入口 |
|---|---|---|
| 首页看板 | 老人、床位、服务、员工、收入、年龄分布、护理等级与预约总览 | `/index` |
| 护理项目 | 护理服务项目、单位、价格、护理要求、启停用 | `/serve/project` |
| 护理计划 | 计划维护、护理项目关联、执行时间/周期/频次 | `/serve/plan` |
| 护理等级 | 等级、护理计划、月度护理费、说明 | `/serve/level` |
| 在院老人 | 老人身份、联系方式、健康摘要、状态、家属绑定 | `/serve/oldPeople` |
| 房型与楼层 | 房型、床位费、房间介绍、楼层、启停用 | `/liveIn/room`、`/liveIn/floor` |
| 床位预览 | 按房间展示空闲/入住/请假床位 | `/liveIn/bedPreview` |
| 入住办理 | 老人、家属、期限、护理等级、床位、押金、签约与费用预览 | `/enterQuit/checkIn` |
| 入住配置 | 押金、护理费、床位费、医保、政府补贴、其他费用 | `/tool/checkInConfig` |
| 合同管理 | 合同编号、协议附件、签约日期、到期与解除 | `/tool/contract` |
| 费用账单 | 老人账单、费用类型、应收金额、支付状态与时间 | `/tool/detail` |
| 健康评估 | 体检报告上传、异步 AI 分析、评分/风险/系统分值/异常项 | `/enterQuit/assessment` |
| 来访管理 | 访客记录、预计到访时间、事由、审批状态 | `/ppointment/reservation` |
| 家属端 | 家属绑定、健康档案、服务下单、预约、账单、合同 | `YiSmartCloud-member-uniapp/` |
| 系统管理 | 用户、角色、菜单、部门、岗位、字典、参数、公告、日志、任务 | `/system/*`、`/monitor/*` |

> 部分业务页面在当前菜单配置中挂在隐藏路由下（例如老人档案、合同、账单、入住配置），但仍可通过对应 URL 和按钮权限访问。

## 项目结构

```text
YiSmartCloud/
├─ YiSmartCloud-background/                 # Spring Boot 多模块后端
│  ├─ YiSmartCloud-admin/                   # 启动模块、配置文件、测试类
│  ├─ YiSmartCloud-common/                  # 通用工具与基础响应
│  ├─ YiSmartCloud-framework/               # Security、JWT、Redis、全局配置
│  ├─ YiSmartCloud-system/                  # 用户、角色、菜单、字典、日志
│  ├─ YiSmartCloud-nursing-platform/        # 养老业务核心模块与 Mapper XML
│  ├─ YiSmartCloud-quartz/                  # 定时任务
│  ├─ YiSmartCloud-generator/               # 代码生成
│  ├─ YiSmartCloud-oss/                     # 对象存储
│  └─ sql/
│     ├─ yismart_could.sql                  # 基础数据库快照
│     └─ mock/                              # 可重复导入的业务 mock 数据
├─ YiSmartCloud-front/                      # Vue 3 管理端
├─ YiSmartCloud-member-uniapp/              # 家属端 UniApp 源码
├─ assets/readme/screenshots/               # README 实际运行截图
├─ docker/                                  # 本地数据库初始化补丁
├─ scripts/                                 # 本地启动、停止与截图脚本
├─ docs/                                    # 运行说明与代码变更记录
├─ docker-compose.local.yml                 # Windows Docker Desktop 本地中间件
└─ README.md
```

## 本地启动（Windows Docker Desktop）

### 1. 启动 MySQL 与 Redis

```powershell
.\scripts\start-local.ps1
```

默认端口：

| 服务 | 容器 | 端口 |
|---|---|---|
| MySQL 8.4 | `yismart-mysql` | `3306` |
| Redis 7 | `yismart-redis` | `6379` |

数据卷为 `yismartcloud_yismart-mysql-data` 与 `yismartcloud_yismart-redis-data`。首次启动会自动导入 `YiSmartCloud-background/sql/yismart_could.sql`。

### 2. 启动后端

```powershell
cd .\YiSmartCloud-background
mvn -pl YiSmartCloud-admin -am -DskipTests package
java -Dfile.encoding=UTF-8 -jar .\YiSmartCloud-admin\target\YiSmartCloud-admin.jar --spring.profiles.active=local
```

后端默认地址：`http://127.0.0.1:8080`。接口文档：`http://127.0.0.1:8080/doc.html`。

将 `YiSmartCloud-background/YiSmartCloud-admin/src/main/resources/application-local.yml.example` 复制为同目录下的 `application-local.yml` 后使用（真实配置文件不会提交到仓库）。配置支持以下环境变量：

```text
MYSQL_HOST / MYSQL_PORT / MYSQL_USER / MYSQL_PASSWORD
REDIS_HOST / REDIS_PORT / REDIS_PASSWORD
```

### 3. 启动管理端

```powershell
cd .\YiSmartCloud-front
npm install
npm run dev
```

Vite 默认监听 `80`，访问 `http://127.0.0.1/`。开发代理将 `/dev-api` 转发到 `http://localhost:8080`。

### 4. 启动家属端

```powershell
cd .\YiSmartCloud-member-uniapp
npm install
npm run dev:h5
```

微信小程序开发与构建：

```powershell
npm run dev:mp-weixin
npm run build:mp-weixin
```

用微信开发者工具导入 `dist/dev/mp-weixin` 或 `dist/build/mp-weixin`。家属端通过 `VITE_API_BASE` 直连后端，请求头使用 `Authorization: Bearer <jwt>`。

## Mock 数据

`YiSmartCloud-background/sql/mock/` 下的脚本使用固定 `9xxxxx` ID 段，先清空旧演示数据，再按模块插入，可重复执行。

| 文件 | 内容 |
|---|---|
| `00_mock_cleanup.sql` | 清理固定 ID 段的旧演示数据 |
| `01_elder_family.sql` | 24 位老人、12 位家属、20 条家属绑定 |
| `02_space.sql` | 4 个演示楼层、12 个房型、34 张床位 |
| `03_nursing_config.sql` | 6 个护理计划、14 个护理项目、33 条计划项目关联、6 个护理等级 |
| `04_checkin_business.sql` | 18 条入住/配置/记录、18 份合同、48 条账单、96 条健康监测、12 条健康评估、20 条访客记录、20 条预约和 15 条家属服务订单 |
| `05_system_demo.sql` | 8 个演示用户、岗位/角色关联、5 条公告、30 条登录日志、30 条操作日志和 10 条任务日志 |

### 统一导入测试类

```text
YiSmartCloud-background/
└─ YiSmartCloud-admin/src/test/java/org/FlyingSparrow/YiSmartCloud/mock/MockDataImportTest.java
```

该测试类按文件名顺序读取 `sql/mock/*.sql`，使用 UTF-8 和 Spring `ScriptUtils` 执行，并校验各模块数量及关键关联。

Windows PowerShell 运行方式：

```powershell
$env:MYSQL_PASSWORD=(docker exec yismart-mysql printenv MYSQL_PASSWORD).Trim()
cd .\YiSmartCloud-background
mvn -pl YiSmartCloud-admin -am -Dtest=MockDataImportTest -DfailIfNoTests=false test
```

可覆盖的环境变量：

```text
MYSQL_HOST=127.0.0.1
MYSQL_PORT=3306
MYSQL_DATABASE=yismart_could
MYSQL_USER=yismart
MYSQL_PASSWORD=<本机数据库密码>
MOCK_SQL_DIR=<自定义 mock SQL 目录>
```

导入后数据库包含以下演示规模（包含仓库原有的少量测试数据）：

- 老人档案 25 条、楼层 6 条、房间 14 间、床位 35 张。
- 护理项目 26 个、护理计划 7 个、护理等级 7 个、计划项目关联 33 条。
- 入住登记 23 条、入住配置 19 条、入住记录 18 条、合同 19 份。
- 账单 48 条、健康监测 96 条、健康评估 13 条。
- 访客记录 20 条、预约 20 条、家属服务订单 15 条、系统用户 10 个。

> mock 数据仅用于本地演示和联调，不应直接用于生产库。导入前请确认数据库为开发环境，并备份已有数据。

## API 与开发约定

- 护理业务接口前缀为 `/serve/...`，前端接口封装在 `YiSmartCloud-front/src/api/serve/`。
- 分页列表统一使用 `startPage()` + `getDataTable()`；写接口使用 `toAjax()`、`success()`。
- 业务异常统一抛出 `ServiceException`，重复提交接口使用 `@RepeatSubmit`。
- Swagger 注解使用 Swagger 2：`io.swagger.annotations.*`，不要混用 OpenAPI 3 注解。
- 前端按钮权限使用 `v-hasPermi`，必须与后端 `@PreAuthorize("@ss.hasPermi(...)")` 保持一致。
- 管理端通过后端菜单动态生成路由；新增页面时优先配置菜单与按钮权限。

## 截图复现

截图脚本位于 `scripts/capture-readme-screenshots.cjs`，使用 Playwright 与管理员令牌按页面清单截图，输出到 `assets/readme/screenshots/`。截图依赖本机运行中的管理端、后端和 mock 数据。

## 常见问题

### 首页出现 `only_full_group_by` 错误

已修正 `ServeDashboardMapper.xml` 中访客审批、账单类型和日期趋势的 `GROUP BY` 表达式，使其与 `SELECT` 表达式一致，兼容 MySQL 8 的默认 `sql_mode`。如果使用旧 jar，请重新打包或替换后端。

### 登录提示验证码失效

验证码开关保存在 `sys_config` 和 Redis 的 `sys_config:sys.account.captchaEnabled`。本地截图或自动化联调可临时关闭，完成后应恢复为 `true`。生产环境建议保持开启。

### 页面有数据但详情打开失败

详情页依赖后端对象存储、PDF 解析或 AI 配置。未配置 OSS/千帆密钥时，列表和编辑仍可使用，但上传报告与 AI 分析会返回配置相关错误。

### 前端启动后无法请求后端

确认：

1. 后端正在监听 `8080`；
2. 管理端使用 `npm run dev`，代理前缀为 `/dev-api`；
3. Docker 中 MySQL/Redis 健康；
4. 浏览器未使用旧的登录 Cookie，必要时清理 `Admin-Token` 后重新登录。

## License

本项目使用 MIT License，详见 [LICENSE](./LICENSE)。
