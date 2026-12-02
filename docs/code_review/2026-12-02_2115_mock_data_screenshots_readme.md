# Mock 数据、导入测试、真实截图与 README 重写

## 变更目标

- 为养老业务各模块提供可重复导入的 mock 数据。
- 提供一个测试工具类，统一导入 SQL 并验证模块数据与关联关系。
- 在本机真实运行环境中导入数据、登录管理端并采集实际页面截图。
- 全量重写根目录 README，替换为真实运行截图与当前开发说明。

## 主要变更

- 新增 `YiSmartCloud-background/sql/mock/00_mock_cleanup.sql` 至 `05_system_demo.sql`。
- 新增 `MockDataImportTest`，按文件名顺序执行 mock SQL，校验各模块数量及老人、床位、合同、账单、订单等关联。
- 新增 `scripts/capture-readme-screenshots.cjs`，使用 Playwright 登录后采集真实页面。
- 新增 `assets/readme/screenshots/` 下 21 张管理端截图，覆盖登录、首页、护理、空间、入住、合同、账单、访客、健康评估和系统管理。
- 全量重写 `README.md`，加入项目定位、技术栈、业务模块、项目结构、Windows Docker 启动、mock 导入、API 约定、FAQ 和真实截图画廊。
- 修复 `ServeDashboardMapper.xml` 在 MySQL 8 `only_full_group_by` 下的访客审批、账单类型及日期趋势分组表达式。

## Mock 数据规模

导入后业务表关键数量：

| 表 | 数量 |
|---|---:|
| `elder_info` | 25（含原有 1 条） |
| `floor` / `room` / `bed` | 6 / 14 / 35 |
| `nursing_project` / `nursing_plan` / `nursing_level` | 26 / 7 / 7 |
| `nursing_project_plan` | 33 |
| `check_in` / `check_in_config` / `check_in_record` | 23 / 19 / 18 |
| `contract` / `bill_detail` | 19 / 48 |
| `health_data_record` / `health_assessment` | 96 / 13 |
| `visit_record` / `reservation` | 20 / 20 |
| `member_service_order` | 15 |
| `sys_user` / `sys_notice` | 10 / 7 |

## 验证

```powershell
$env:MYSQL_PASSWORD=(docker exec yismart-mysql printenv MYSQL_PASSWORD).Trim()
cd .\YiSmartCloud-background
mvn -pl YiSmartCloud-admin -am -Dtest=MockDataImportTest -DfailIfNoTests=false test
```

- 测试结果：`Tests run: 1, Failures: 0, Errors: 0, Skipped: 0`。
- 关联校验通过：入住与老人、入住配置与入住、入住记录与老人/床位/护理等级、账单与老人、家属订单与家属/老人/护理项目均为 0 异常。
- `GET /serve/dashboard/summary` 返回 `code=200`，首页显示 25 位老人、35 张床位、20 条服务、10 位员工和 44590 元收入。
- 管理端 `http://127.0.0.1/`、后端 `http://127.0.0.1:8080/`、MySQL `3306`、Redis `6379` 均正常。
- Windows Docker context 为 `desktop-linux`；WSL 内未发现原生 `mysqld` / `redis-server` 进程，项目中间件由 Windows Docker Desktop 承载。
- 截图文件已检查宽高与文件大小，均为实际 1600px 宽页面截图。
- 验证码已恢复为开启：`sys_config` 与 Redis 中的 `sys.account.captchaEnabled=true`。
