# 界面与 PyCharm 2026.3 的对齐记录（实测驱动）

> 本文记录「把应用界面按 PyCharm 实际渲染效果对齐」这一轮的做法、测量数据、改动与遗留差异。
> 原则：**不靠肉眼猜** —— 先在本机跑起 PyCharm 2026.3 逐项量出 dp 值，再改应用，最后在真机（2in1 模拟器）上复测。

## 1. 参照来源与方法

| 项 | 值 |
|---|---|
| PyCharm | 2026.3，安装 `D:\PyCharm 2026.2.2`（build `PY-263.7307.206`），配置 `%APPDATA%\JetBrains\PyCharm2026.3` |
| 关键配置 | `ui.lnf.xml`：`TOOL_WINDOW_LEFT/RIGHT_SIDE_CUSTOM_WIDTH = 59`、`SHOW_TOOL_WINDOW_NAMES = true`；`other.xml`：`fontSize = 12.0`；编辑器默认字号 13（`fontSizeToResetEditor`） |
| 参照截图 | 窗口 client 区 1050×700dp 与 1400×900dp（DPI 200%，scale 2.0），激活态；裁剪图与脚本见 `_cache/uiref/` |
| 测量方法 | PIL 逐像素扫描（色带/边界/行距/圆角拟合）+ 已知配置交叉校验；dp = px / 2.0 |
| 应用侧 | DevEco「MateBook Pro」2in1 模拟器，3120×2080，density 304 → **1.9 px/vp**；`dumpLayout` 取 bounds + `snapshot_display` 截图 |
| 复测方法 | 每批次构建 HAP → 安装 → dump/截图 → 与 PyCharm 数值逐项对比（证据见第 4 节） |

## 2. 测量对照表（PyCharm 实测 vs 应用）

| 元素 | PyCharm 2026.3 实测 | 应用（改前） | 应用（改后） | 判定 |
|---|---|---|---|---|
| 左/右工具窗竖条宽 | 61.5 / 60.0 dp | 50 vp | **59 vp**（112px） | ✅ |
| 主工具栏（菜单/工具栏行）高 | 42.5 dp（含 1dp 顶部亮边） | 38 vp | **43 vp**（82px） | ✅ |
| 状态栏高 | 32 dp（64px） | 24 vp | **32 vp**（61px） | ✅ |
| 编辑器标签栏高 | 40 dp | 34 vp | **40 vp**（76px） | ✅ |
| 选中标签药丸 | 28 dp，1dp 整圈描边 `#2E4D89` + 底 `#233558` | 34 vp + 4vp 下划线 | **28 vp 药丸 + 1vp 描边**（53px，底色 `#FF233558`） | ✅ |
| 标签文字色 | 选中 `#D1D3D9` / 未选中 `#B3B7BE` | `#DFE1E5` / `#9DA0A8` | 已按实测调整 | ✅ |
| 标签关闭按钮 | 只在选中标签上 | 每个标签都有 | **仅选中标签** | ✅ |
| 工具窗标题区高 | 42 dp | 28 vp（左）/ 30 vp（右） | **42 vp**（80px） | ✅ |
| 工具窗标题左内边距 | ≈16~18 dp | 10 vp | **16 vp** | ✅ |
| 项目树行高 | 24 dp | 24 vp | 24 vp（不变） | ✅ |
| 项目树每级缩进 | 19 dp（38px@2x） | 14 vp | **19 vp**（36px） | ✅ |
| 项目树选中行底色 | `#33353B`（灰） | `#2A4371`（蓝） | **`#33353B`** | ✅ |
| 编辑器字号 | 13 | 14 | **13** | ✅ |
| 编辑器行高（13 号字） | 22 dp（44px@2x） | 18.85 vp（1.45×） | **22 vp**（1.6923×，42px） | ✅ |
| 编辑器装订区（gutter）宽 | 67.5 dp（135px@2x） | 43.6 vp | **67.4 vp**（行号右缘距左缘 24.2vp vs 实测 24.5dp） | ✅ |
| 菜单弹层（右键/下拉） | 宽 **322.5 dp**、项行高 **26.5 dp**、背景 `#26282C`、字号 12 | 主菜单下拉 280 / 编辑器右键 240；行高 26 | 统一 **322 vp**（行高 26 vp 与实测基本一致，不改） | ✅ |
| 主菜单形态 | **☰ 汉堡**（1050dp 与 1400dp 实测都不显示菜单标题，点 ☰ 横向展开） | 汉堡（默认） | 汉堡 + **展开时 `»` 溢出** | ✅ |
| 工具窗竖条图标 | expui 官方 20×20（深色 `#CED0D6` / 浅色 `#6C707E`） | 自绘 `tw*`（部分缺图/0 字节） | **58 个官方图标（29 对深浅）**，映射见 [ICON_MAP.md](ICON_MAP.md) | ✅ |
| 编辑器上方导航条 | **没有**（标签栏下方直接是代码；路径在状态栏左侧） | 26vp 面包屑栏 | **默认隐藏**（菜单可开） | ✅ |
| 工具窗标题栏动作图标 | 焦点不在面板时**不显示**，hover 才出现 | 7 个图标常显 | **hover/菜单打开时才显示** | ✅ |
| 状态栏组成 | 左：工程›文件（带图标）；右：光标/换行符/编码/缩进/类型/解释器，**无 VCS 段** | 右侧多「示例工程」段；左纯文字 | 删除 VCS 段；左侧加工程/文件图标 | ✅ |
| 标签栏首标签内边距 | 编辑岛左缘到首标签图标 ≈14.5 dp | 8 vp | **+6 vp**（≈14） | ✅ |
| 标签 hover 态 | 未选中标签 hover 有浅底 | 无 | 加 `tabHoverBg` | ✅（代码级） |
| 小岛间隙 | 5.5 dp | 6 vp | 6 vp（不变） | ✅ |
| 小岛圆角 | 截图像素拟合约 8~16dp（抗锯齿影响） | 20 vp | **10 vp**（方向稿 A 确认，真机 ui6） | ✅ |
| 最大化后编辑器视口 | 文字层/当前行高亮铺满编辑区 | 只到内容宽度（1022px，右侧空白点不到） | **铺满 2248px** | ✅ |

## 3. 改动清单（按文件）

| 文件 | 改动 |
|---|---|
| `common/Theme.ets` | `lineHeightRatio` 1.45→1.6923（22/13）；标签文字色按实测；新增 `listSelectedBg`（深 `#33353B` / 浅 `#D4E2FF`） |
| `model/Models.ets` | 编辑器默认字号 14→13 |
| `pages/Index.ets` | 竖条默认 59 + 一次性迁移（`uiParityVersion`）；菜单默认汉堡；`»` 溢出弹层 + `menuTitleBudget`（含汉堡展开分支）；标签栏 40vp / 药丸 28vp；工具窗标题区 42vp；`RIGHT_STRIP_TOP` 43；关闭按钮仅选中标签；顶部导航条默认隐藏；标签栏左内边距 +6vp 与未选中标签 hover 底色 |
| `view/MenuBarView.ets` | `MENU_BAR_HEIGHT` 43；`menuBudget` / `visibleMenuCount()` / `overflowAnchorX()` / `hiddenTitles()` / `»` 按钮；工程部件与 VCS 部件限宽（200/140vp） |
| `view/ToolBarView.ets` | `TOOLBAR_HEIGHT` 43 |
| `view/StatusBarView.ets` | 状态栏高 24→32；删除右侧 VCS/工程段；左侧导航条加工程图标与文件类型图标 |
| `view/ProjectTreeView.ets` | 标题栏 28→42；缩进步长 14→19；选中行用 `listSelectedBg`；标题左内边距 10→16；标题栏动作组改为 hover 才显示 |
| `view/CodeEditor.ets` | 新增 `viewportW`（根 Scroll `onAreaChange`）与 `layerWidth()`：文本层/当前行高亮/输入层宽度 = max(内容宽, 视口宽−行号槽)，修掉最大化后右侧空白点不到光标 |
| `resources/rawfile/icons/` | 新增 58 个 PyCharm expui 官方 SVG（`pw*` 深色 29 / `lw*` 浅色 29，Apache-2.0，逐字节取自 jar）；修复 `terminal` 缺图、`console.svg` 0 字节、`wordbook` 无素材 3 个坏引用 |

迁移说明：`uiParityVersion < 1` 时把「仍是旧默认值」的竖条宽 50 改为 59、编辑器字号 14 改为 13；用户手动改过的值保留。

## 4. 真机验证证据

| 批次 | 构建 | 证据（`_cache/device2/`） | 结论 |
|---|---|---|---|
| ui0（基线） | 11:09 版 | `dv_61_launch.*`（旧包已覆盖，注明出处） | 基线 |
| batch1 | 11:26 版 | `ui1_window.*` / `ui1_max.*` / `ui1_overflow_open.*` / `ui1_overflow_menu.*` / `ui1_MEASUREMENTS.md` | 竖条 58.9vp、行距 36px、合并菜单 + `»` 可用 |
| batch2 | 11:46 版 | `ui2_window.*` / `ui2_max_clickright.*` / `ui2_narrow.*` / `ui2_MEASUREMENTS.md` | 顶栏 43.2vp、状态栏 32.1vp、标签栏 40vp、药丸 27.9vp、标题区 42.1vp、缩进 18.95vp、行高 22.1vp、图标 13/13 有图形、最大化视口 2248px 铺满 |
| batch3/4 | 12:06 版 | `ui3_window.*` / `ui3_twotabs.*` / `ui3_tabs_3x.png` / `ui3_narrow_open.*` / `ui3_narrow_overflow.*` / `ui3_narrow_overflow_menu.*` / `ui3_light_window.*` | 窄窗（1216px≈640vp）展开菜单：只见「文件/编辑/»」，`»` 弹层列出其余 9 项且可展开；树选中行灰色；选中标签有 ×、未选中无 ×；浅色主题下竖条为浅色图标 |
| batch5 | 12-06 16:09 版 | `ui5_window.*` / `ui5_max.*` / `ui5_hamburger.*` | 顶部面包屑默认消失（dump 无顶部路径行、代码行 1 紧接标签栏）；状态栏右侧无「示例工程」、左侧带图标；工具窗标题栏动作图标默认隐藏；☰ 展开 11 个标题正常 |
| batch6（A 方向） | 12-11 11:41 版 | `ui6_clean.*` / `ui6_radius_before_after.png` | 岛屿圆角 20→10（真机对比图：面板左上角明显收紧，更贴近 PyCharm 实测 8~16dp） |
| batch7（gutter） | 12-11 12:00 版 | `ui7_gutter.*` / `ui7_gutter_compare.png` | 装订区 43.6→**67.4vp**（PyCharm 2026.3 实测 67.5dp；行号右缘 24.2vp vs 实测 24.5dp；对比图左 PyCharm / 右应用） |
| batch8（菜单） | 12-11 12:11 版 | `ui8_viewmenu.*` / `ui8_menu_compare.png` | 主菜单下拉 280→322、编辑器右键 240→322（PyCharm 实测 322.5dp）；项距实测 25.8~26.3vp vs PyCharm 26.5dp；对比图左 PyCharm / 右应用 |
| PyCharm 参照 | — | `_cache/uiref/ref_1050dp.png` / `ref_1400dp.png` / `crops/` / `MEASUREMENTS.md`；图标映射 → [ICON_MAP.md](ICON_MAP.md) | 测量原始数据与图标映射 |

> 说明：batch3/4 的采集在 device-ui 子代理被中途停止时完成，**证据文件已全部落盘并由 Lead 直接复核**（树选中色采样 (56,57,62)≈#33353B、标签药丸/关闭按钮截图、窄窗溢出 dump、浅色主题截图）。

## 5. 已知差异（暂不对齐 / 待确认）

1. **导航条**：PyCharm 2026.3 编辑器上方没有导航条，路径显示在状态栏左侧 —— 应用已改为**默认隐藏顶部面包屑**（状态栏左侧路径与 PyCharm 一致）；「视图 → 显示导航栏」仍可临时打开顶部栏（应用自身功能，默认不显示）。
2. **顶栏项目色渐变**：PyCharm 顶栏左侧有项目色渐变（实测 `#334C36 → #26282C`，随项目色变化）；应用保持纯色（避免把项目色误当品牌色）。
3. **系统标题栏**：HarmonyOS 浮窗由系统绘制标题栏与窗控按钮（− □ ×），无法像 PyCharm 那样把窗控并入应用顶栏。
4. **小岛圆角**：主题 `Island.arc = 20`，但截图像素拟合约 8~16dp（抗锯齿/拟合误差），未擅自改。
5. **单词本图标**：PyCharm 2026.3 安装包里没有对应 stripe 素材（可能来自第三方插件），应用侧 `wordbook` 未渲染，图标保持缺失/兜底。
6. 编辑器装订区宽度（PyCharm 约 64dp，应用 43.6vp，差异原因未定）、弹层圆角、菜单弹层尺寸等**尚未逐项测量**；面板标题行高实测 45dp（应用 42vp，差 3vp 暂未改）。
7. 本轮未采集「端点」面板截图（「更多工具窗…」弹窗在 dumpLayout 里不可见、滚动位置随机，误中相邻面板；功能代码未改，前一轮有 `final_09/dv_50` 证据）。

## 6. 复现方式

```powershell
# PyCharm 参照测量（需要 PyCharm 2026.3 打开一个工程）
python _cache\uiref\_tools\capture_refs.py      # 1050dp / 1400dp 截图 + 测量
python _cache\uiref\_tools\measure.py            # 输出 measurements.json / MEASUREMENTS.md

# 应用侧构建 + 真机测量
powershell -File scripts\build-hap.ps1
powershell -File scripts\device\device.ps1 install
powershell -File scripts\device\device.ps1 start
powershell -File scripts\device\device.ps1 dump
powershell -File scripts\device\device.ps1 shot
```
