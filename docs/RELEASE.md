# 上架发布清单（AppGallery）

> 本文是 HarmonyPyIDE 上架 AppGallery 的操作清单。账号功能已按 Account Kit 官方 UI 组件实现；
> 真正的登录成功依赖 AppGallery Connect 的**应用创建 + 账号服务开通 + 签名证书指纹登记**。

## 1. 应用创建（AGC，约 5 分钟）

1. 打开 [AppGallery Connect](https://developer.huawei.com/consumer/cn/service/josp/agc/index.html) → 我的应用 → 新建应用；
2. 包名必须与工程一致：**`com.harmonyide.python`**（见 `AppScope/app.json5` → `bundleName`）；
3. 应用名称：`鸿蒙 Python IDE`；分类：工具/开发；
4. 记录 **App ID**（后续签名与审核都会用到）。

## 2. 签名证书（release）

上架必须用 **release 证书 + Profile**，当前工程是 DevEco 自动生成的 debug 证书。步骤：

1. DevEco Studio → File → Project Structure → Signing Configs → 登录华为账号；
2. 勾选 `Automatically generate signature`（生成调试证书），或按官方文档在 AGC「证书、APP ID 和 Profile」里申请**发布证书**与 **Profile**；
3. 把发布证书/Profile 的路径填入 `build-profile.json5` 的 `signingConfigs`（新增 `release` 配置），并把 `products[].signingConfig` 指向它；
4. 构建 release HAP：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\build-hap.ps1 -Mode release
```

## 3. 华为账号服务开通（登录真正可用的前提）

1. AGC → 我的应用 → 选择应用 → **华为账号**（或「构建 → 华为账号」）→ 开通；
2. 在「证书指纹」中登记**发布证书的 SHA-256 指纹**（与 App ID 绑定）；
3. 若使用调试证书测试，也要登记调试证书指纹，否则登录返回 `1001502002`（应用未授权）；
4. 应用内登录入口：顶栏右侧头像/账号按钮 → 华为账号 → 勾选同意隐私政策 → 官方「华为账号登录」按钮。

## 4. 上架材料

| 材料 | 说明 |
|---|---|
| 应用图标 | 2026x2026 PNG（`AppScope/resources` 已有 `layered_image`，需替换为正式图标） |
| 应用截图 | 至少 3 张，建议：主编辑器、数据视图表格、运行输出；分辨率按 AGC 要求（平板/2in1） |
| 应用介绍 | 见下方文案草稿 |
| 隐私政策 | **必须提供可公开访问的 URL**；完整版见 [PRIVACY.md](PRIVACY.md)（托管到 AGC 或自有站点后把 URL 填入 AGC） |
| 权限说明 | 仅 `ohos.permission.INTERNET`（联网：pip 在线安装/账号服务握手） |
| 年龄分级 | 建议 3+（开发工具，无内容风险） |

### 应用介绍（草稿）

```text
鸿蒙 Python IDE —— 面向鸿蒙平板与鸿蒙 PC（2in1）的 Python 集成开发环境。
内置 CPython 3.12 运行时，开箱即用：项目树、语法高亮编辑器、运行/控制台、交互式 REPL、
pip 离线安装、覆盖率、Web 路由（端点）、数据视图（CSV/TSV/JSON 表格）、结构视图与 TODO 面板。
支持华为账号登录（Account Kit，仅在你主动点击登录时获取 unionID/openID，不含手机号与真实姓名）。
```

## 5. 审核注意

- 账号登录**必须使用官方组件**（本项目已改为 `LoginWithHuaweiIDButton`，见 `view/HuaweiLoginButton.ets`）；自定义按钮仅作为设备不支持官方组件时的兼容降级；
- 隐私政策需在登录/首次启动前可访问，且与账号获取信息一致（unionID/openID/idToken/authorizationCode）；
- 应用不得在未同意隐私政策时发起账号登录（本项目：勾选协议后才渲染登录按钮）；
- 联网权限用途需在隐私政策与应用介绍中说明（pip 在线安装、账号服务）。

## 6. 当前状态

| 项 | 状态 |
|---|---|
| 账号登录（官方按钮） | ✅ 代码已集成；等待 AGC 开通账号服务 + 指纹登记后真机验证 |
| 权限声明 | ✅ `ohos.permission.INTERNET` |
| release 签名 | ⏳ 需要 AGC 证书/Profile（按第 2 节操作） |
| 隐私政策 URL | ⏳ 需要托管完整版并在 AGC 填写 |
| 截图/图标/介绍 | ⏳ 需按第 4 节准备 |

> 说明：模拟器/未配置 AGC 时，登录会原样返回错误码（如 1001502002），不会假装成功。
