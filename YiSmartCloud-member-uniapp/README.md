# 颐智云家属端（uni-app）

## 运行

```bash
npm install
npm run dev:h5
npm run dev:mp-weixin
```

浏览器预览地址以终端输出为准（默认 `http://localhost:5173`）。

源码位于 `src/`。使用微信开发者工具导入 `dist/dev/mp-weixin`。生产构建：

```bash
npm run build:h5
npm run build:mp-weixin
```

产物目录为 `dist/build/mp-weixin`。

## 配置

- `.env.development` / `.env.production` 中的 `VITE_API_BASE` 指向后端根地址。
- 微信小程序 appid 见 `manifest.json`。
- 登录使用 `/serve/member/user/login`（微信手机号授权）或 `/serve/member/user/basic-login`（手机号演示登录）。
- 鉴权请求头为 `Authorization: Bearer <jwt>`。

## 页面

主包：首页、家人、绑定家人、服务、服务详情、订单确认、登录、我的。

分包 `pages/subPages`：健康档案、健康详情、预约、预约记录、机构介绍、账单、合同、订单、取消订单、订单详情、支付结果、搜索。
