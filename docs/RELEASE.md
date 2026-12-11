# 上架发布清单（AppGallery）

> 本文是 HarmonyPyIDE 上架 AppGallery 的操作清单。账号功能已按 Account Kit 官方 UI 组件实现；
> 发布证书 / Profile / 签名包均已在 2026-12-11 完成本地链路验证。

## 1. 应用创建（AGC）—— ✅ 已完成

| 项 | 值 |
|---|---|
| APP ID | `6917624159567965909` |
| 应用名称 | `鸿蒙 Python IDE` |
| 包名 | `com.harmonyide.python`（与 `AppScope/app.json5` 一致） |
| 应用类型/分类 | HarmonyOS 应用 / 应用 |
| 支持设备 | 平板、PC/2in1（与 `module.json5` 的 deviceTypes 一致） |
| 默认语言 | 简体中文 |

## 2. 签名证书（release）与 .app —— ✅ 已打通（无需 DevEco 图形界面）

| 项 | 值 |
|---|---|
| 发布证书 | `harmony-pythonide-release`（SHA256withECDSA，失效 2029-12-11） |
| 发布 Profile | `harmony-pythonide-release`（类型：发布；失效 2029-12-11） |
| 证书指纹 | 创建 Profile 时**已自动关联**到应用 |
| 上架包 | `build/outputs/release/HarmonyPyIDE-release-signed.app`（12.9 MB，`verify-app` 通过） |

构建上架包（hvigor **官方签名**，一键）：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File scripts\build-release.ps1
```

原理：hvigor 支持本地签名源 `.sign/sign-config.json5`（优先级高于 `build-profile.json5`），
其密码为 AES-GCM 密文、配套 `material/` 目录材料。`scripts/gen-sign-material.mjs` 会生成材料、
加密 `_cache/release/password.txt` 中的密码并写 `.sign/`；随后 `hvigorw assembleApp` 直接产出官方签名 `.app`。

> `_cache/release/password.txt` 请妥善保管（丢失只能重新申请证书）；`.sign/` 已在 `.gitignore` 中，勿提交。
## 3. 华为账号服务—— ✅ 已开通（指纹自动关联）

1. 创建发布证书后，AGC 已自动把发布证书指纹关联到应用；
2. 登录链路已在模拟器验证：账号对话框 → 官方「华为账号登录」按钮 → 拉起系统登录页；
3. 若真机登录返回 `1001502002`，到 AGC「华为账号」页确认服务已开通、指纹已登记（调试证书指纹也需登记）。

## 4. 上架材料（待准备）

| 材料 | 说明 |
|---|---|
| 应用图标 | 2026x2026 PNG（`AppScope/resources` 已有 `layered_image`，建议替换为正式图标） |
| 应用截图 | 至少 3 张：主编辑器、数据视图表格、运行输出；分辨率按 AGC 要求（平板/2in1） |
| 应用介绍 | 见下方文案草稿 |
| 隐私政策 | **必须提供可公开访问的 URL**；完整版见 [PRIVACY.md](PRIVACY.md)（填真实联系方式后托管） |
| 权限说明 | 仅 `ohos.permission.INTERNET`（联网：pip 在线安装/账号服务握手） |
| 年龄分级 | 建议 3+（开发工具，无内容风险） |

### 应用介绍（草稿）

```text
鸿蒙 Python IDE —— 面向鸿蒙平板与鸿蒙 PC（2in1）的 Python 集成开发环境。
内置 CPython 3.12 运行时，开箱即用：项目树、语法高亮编辑器、运行/控制台、交互式 REPL、
pip 离线安装、覆盖率、Web 路由（端点）、数据视图（CSV/TSV/JSON 表格）、结构视图与 TODO 面板。
支持华为账号登录（Account Kit，仅在你主动点击登录时获取 unionID/openID，不含手机号与真实姓名）。
```

## 5. 提交上架

1. AGC → 应用上架 → 上传 `_cache/release/out/entry-release-signed.hap`；
2. 填写应用信息（名称/分类/介绍/截图/隐私政策 URL/权限说明/年龄分级）；
3. 保存并提交审核（一般 1~3 个工作日）。

## 6. 审核注意

- 账号登录**必须使用官方组件**（已改为 `LoginWithHuaweiIDButton`，见 `view/HuaweiLoginButton.ets`）；自定义按钮仅作设备不支持官方组件时的兼容降级；
- 隐私政策需在登录/首次启动前可访问，且与账号获取信息一致（unionID/openID/idToken/authorizationCode）；
- 应用不得在未同意隐私政策时发起账号登录（本项目：勾选协议后才渲染登录按钮）；
- 联网权限用途需在隐私政策与应用介绍中说明（pip 在线安装、账号服务）。
