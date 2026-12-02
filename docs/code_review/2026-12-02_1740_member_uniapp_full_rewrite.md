# 家属端 uni-app 全量重写

## 变更目标

- 按历史 `mp-weixin` 页面清单与业务流程，对 `YiSmartCloud-member-uniapp` 做全量对比重写。
- 将 HBuilderX 根结构迁移为标准 uni-app CLI 工程（`src/` + Vite）。
- 统一请求、登录态、导航、分页和状态展示，修复旧页面字段与当前后端模型不一致的问题。
- 本轮只改小程序端，不修改后端服务。

## 主要变更

- 工程化：新增 `package.json`、`vite.config.js`、`.env.development`、`.env.production`、README；源码迁入 `src/`。
- 公共层：重写 `utils/request.js`，统一 `Authorization: Bearer <jwt>`、401 跳转、错误提示和分页解包；新增 `utils/auth.js`、`utils/format.js`、`ConfirmPopup`。
- 公共组件：适配自定义导航、底部导航、空状态、确认弹层。
- 主包页面：重写首页、登录、家人列表、绑定家人、服务列表、服务详情、订单确认、我的。
- 分包页面：重写预约、预约记录、账单、合同、健康档案、健康趋势、订单、取消订单、订单详情、搜索、支付结果、机构介绍、预约须知、时间选择。
- 业务链路：恢复“服务详情校验 → 确认页 → 下单 → 结果页”，预约支持时段余量，订单/账单支持本地筛选，家人支持账单、健康、解绑入口。
- 字段对齐：家属绑定使用 `elderName/phone/relation`；订单使用 `totalAmount/status/expectedServiceTime`；账单使用 `amount/payStatus`；合同使用 `contractName/agreementPath`；健康使用 `heartRate/bloodPressureHigh/bloodPressureLow/measureTime`。

## 验证

- `npm install` 成功。
- `npm run build:mp-weixin` 成功，产物目录 `dist/build/mp-weixin`。
- 构建产物路由校验：主包 8 页 + 分包 15 页，共 23 页，页面 `.js/.json/.wxml/.wxss` 缺失数为 0。
- 后端工作区未保留本轮改动。

## 待联调

- 合同与健康接口依赖后端重写后的最终路径与返回结构。
- 微信手机号授权登录需在真机或已配置 appid 的开发者工具中验证。
