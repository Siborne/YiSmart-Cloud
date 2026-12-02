# YiSmartCloud — Agent / 协作者说明

本文件供 AI Agent 与开发者快速对齐仓库结构与工作方式。详细编码约定见仓库 [`.cursor/rules/`](.cursor/rules/)（含 `project-modules-and-stack.mdc` 等）。

## 命名说明

本仓库使用根目录 **`Agents.md`**。部分工具或文档习惯 **`AGENTS.md`**（全大写）；若你的环境只认其中一种文件名，可将本文件视为等价入口或自行增加符号链接/副本。

## 项目是什么

基于 **若依 RuoYi-Vue 3.8.9** 的「颐智云」全栈：Spring Boot 多模块后端 + Vue 3（Vite）管理端。业务品牌与包名为 **`org.FlyingSparrow.YiSmartCloud`**。

## 目录结构（高频）

| 路径 | 说明 |
|------|------|
| `YiSmartCloud-background/` | 后端 Maven 父工程与子模块 |
| `YiSmartCloud-background/YiSmartCloud-admin/` | **启动模块**（Spring Boot 入口） |
| `YiSmartCloud-background/YiSmartCloud-nursing-platform/` | **护理/颐养业务默认落点**（`serve` 包、MyBatis XML） |
| `YiSmartCloud-front/` | 前端（`npm run dev`，Vite） |
| `YiSmartCloud-member-uniapp/` | 家属端 UniApp 源码（Vue3 + Vite；`npm run build:mp-weixin` → `dist/build/mp-weixin`） |
| `mp-weixin/` | 历史微信小程序编译产物（对照用；日常改 `YiSmartCloud-member-uniapp`） |

## 技术栈摘要

- 后端：Java **11**，Spring Boot **2.5.x**，MyBatis-Plus，PageHelper，Spring Security；接口文档 **Knife4j + Swagger 2**（`io.swagger.annotations`）。
- 管理端：Vue **3**、`script setup`、Element Plus、Pinia、Axios；开发代理 **`/dev-api`** → 后端（见 `YiSmartCloud-front/vite.config.js` 中 `baseUrl`，默认 `http://localhost:8080`）。
- 家属端小程序：`YiSmartCloud-member-uniapp`，直连后端根地址（`VITE_API_BASE`），鉴权头为 **`Authorization`** 携带 **Bearer** JWT。

## 本地开发（要点）

1. 配置数据源与 Redis：使用 `YiSmartCloud-admin` 下 profile（参考 `application-druid-example.yml` 等示例），**勿将含真实密码的配置提交入库**。
2. 启动后端：在 `YiSmartCloud-background/YiSmartCloud-admin` 运行 Spring Boot 主类（默认端口常与前端代理一致，如 **8080**）。
3. 启动前端：在 `YiSmartCloud-front` 执行 `npm install`（首次）、`npm run dev`；页面请求以 `/dev-api` 为前缀。
4. 家属端小程序：在 `YiSmartCloud-member-uniapp` 执行 `npm install`、`npm run dev:mp-weixin` 或 `npm run build:mp-weixin`，用微信开发者工具打开编译目录（见该目录 `README.md`）。

## 业务 API 与前端约定

- 护理模块 HTTP 前缀多为 **`/serve/...`**；前端接口封装在 **`YiSmartCloud-front/src/api/serve/`**，页面在 **`src/views/serve/`** 等目录。
- 菜单与路由主要由**后端菜单**动态下发；新增页面通常需配置菜单与按钮权限，并与 `@PreAuthorize` / `v-hasPermi` 标识一致。

## Agent 工作约定

- 遵守 **`.cursor/rules/`** 下各 `*.mdc`（分层、权限、Mapper、Vue、UTF-8 等）。
- 所有文本/源码文件使用 **UTF-8**。
- 对仓库做**实质性代码或规则变更**后，在 **`docs/code_review/`** 新增一条当日记录（见 `code-change-review-log` 规则）。
- **勿提交**：`**/target/**`、本地 IDE 私货（如未忽略的 `.idea/workspace.xml`）、含密钥的 `application-*.yml`。

## Maven 模块（后端）

| 模块 | 职责 |
|------|------|
| `YiSmartCloud-admin` | **启动模块** — Spring Boot 入口，聚合配置，无业务逻辑 |
| `YiSmartCloud-framework` | 安全（Spring Security + JWT）、Redis、全局配置、拦截器 |
| `YiSmartCloud-system` | 系统管理 — 用户、角色、菜单、字典、参数 |
| `YiSmartCloud-common` | 公共工具 — `BaseController`、`AjaxResult`、`SecurityUtils`、AI 客户端 |
| `YiSmartCloud-nursing-platform` | **养老业务核心** — 所有 `/serve/` 控制器、服务、VO、MyBatis XML |
| `YiSmartCloud-quartz` | 定时任务 |
| `YiSmartCloud-generator` | 代码生成（Velocity 模板） |
| `YiSmartCloud-oss` | 对象存储（Aliyun OSS） |

## 后端开发关键约束

### ⚠️ Swagger 注解类型（易错）

本项目使用 **Swagger 2** 注解（`io.swagger.annotations`）：`@Api`、`@ApiOperation`、`@ApiParam`。**不要**使用 springdoc/OpenAPI 3 注解（`io.swagger.v3.oas.annotations`）。

### API 文档访问

启动后访问 Knife4j 文档 UI：`/doc.html`（默认端口 8080）。OpenAPI JSON：`/v3/api-docs`。

### 架构模式

```
Controller (@RestController, @PreAuthorize, @Log, @Api)
  → Service (业务校验, @Transactional)
    → Mapper (BaseMapper 简单 CRUD; 自定义 XML 处理 JOIN、树、统计)
```

- 控制器通过 `toAjax()`、`success()`、`getDataTable()` 返回 `AjaxResult`（分页用 `startPage()`）
- 业务异常统一抛 `ServiceException`，不要在控制器散落校验
- 写接口易重复提交的加 `@RepeatSubmit`（`org.FlyingSparrow.YiSmartCloud.common.annotation.RepeatSubmit`）

### 后端分层约定

- **`domain/`** — 持久化实体，继承 `BaseEntity`（含 `createTime/createBy/updateTime/updateBy/remark`）。非列字段用 `@TableField(exist = false)` 标注来源（JOIN 查询）
- **`vo/`** — 接口返回对象，标注 `@ApiModel`/`@ApiModelProperty`（Swagger 2）
- **`dto/`** — 请求/聚合 DTO，不加 `@TableName/@TableField`，用 `@Data`
- **Mapper XML** — 共享列列表用 `<sql id="selectXxxVo">` + `<include refid="..."/>`；动态条件用 `<where>` + `<if>`；批量删除用 `<foreach collection="array">`

## 前端开发关键约束

### 权限标识对齐

按钮权限用 `v-hasPermi="['module:entity:action']"`，必须与后端 `@PreAuthorize("@ss.hasPermi('module:entity:action')")` 完全一致。权限标识统一用 `list/query/add/edit/remove/export`。

### 标准 CRUD 函数名

`getList`、`handleQuery`、`resetQuery`、`handleAdd`、`handleUpdate`、`handleDelete`、`handleExport`。

### 交互代理

表单重置用 `proxy.resetForm`，提示/确认用 `proxy.$modal`，导出用 `proxy.download`。

### API 函数命名

`listX`/`getX`/`addX`/`updateX`/`delX`，与页面调用一一对应。统一使用 `@/utils/request`，GET 用 `params`，POST/PUT 用 `data`。

### 路由

业务菜单与路由主要由**后端菜单数据动态下发**（若依惯例），日常增页优先走菜单配置；非必要不依赖大量手写静态路由。
