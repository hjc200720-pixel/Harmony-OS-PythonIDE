# PyCharm 2026.3 官方工具窗图标提取与映射（ICON_MAP）

> 生成者：teammate `icon-align`（task-8）
> 来源：`D:\PyCharm 2026.2.2`（build **PY-263.7307.206**，即 2026.3）
> 产物目录：`entry/src/main/resources/rawfile/icons/`（**29 个深色 `pw*.svg` + 29 个浅色 `lw*.svg` = 58 个新增文件**，未改动任何既有文件）
> 许可：JetBrains expui 图标为 **Apache License 2.0**（每个 SVG 头部保留 JetBrains 版权声明，内容未修改），与 `docs/LICENSES.md` 现有用法一致。

## 0. 一句话结论

- 扫描 **1896 个 jar**（`lib/**` + `plugins/**`）、索引 **6560 个 SVG 资源**；共发现 **47 个 `<toolWindow>` EP / 39 个 id**。
- 需求清单 25 个工具窗：**22 个找到官方 SVG**（每个都同时提供深色 + 浅色两份）；`Gradle` / `Maven` / `Plots` **本安装没有对应图标**（如实标注，见 §3）。
- **主题配对**：`pw*` = 深色主题（新 UI `#CED0D6`，Database 旧调色板 `#AFB1B3`）；`lw*` = 浅色主题（`#6C707E`，Database 旧调色板 `#6E6E6E`）。**22 个需求图标全部有成对浅/深版本**；额外素材也全部成对（共 29 对）。
- 所有文件均为 jar 内原始 SVG **逐字节复制**（58/58 md5 与源资源一致），未重绘、未改内容、未转格式。

## 1. 提取方法与证据链

1. **工具窗 EP 扫描**：遍历全部 jar 的 `META-INF/*.xml`，正则抓 `<toolWindow … id=… icon=…>` → `插件 jar / 插件 xml / id / icon 引用`。
2. **图标引用解析（关键）**：EP 里 `icon=` 多是 Kotlin/Java 图标类字段（如 `AllIcons.Toolwindows.ToolWindowProject`、`PythonIcons.Python.PythonPackages`）。自写 **JVM class 解析器**（常量池 + `<clinit>` 字节码 `ldc/putstatic` 配对，见 `_cache/uiref/_tools/parse_class.py`），得到「字段 → 资源路径」精确映射。
3. **旧 → 新 UI 映射**：`lib/intellij.platform.icons.jar!PlatformIconMappings.json` 是平台自带的 new-UI 映射表（如 `toolwindows/toolWindowChanges.svg → expui/toolwindows/vcs.svg`），用它把 `AllIcons` 旧路径转成 expui 新路径，避免「按名字猜」。
4. **深色变体**：同名 `_dark.svg` / `@20x20_dark.svg` 优先（20px 与现有竖条 20dp 一致）。
5. **浅色变体**：把深色路径的 `_dark` 后缀去掉（`@20x20_dark.svg → @20x20.svg`，`X_dark.svg → X.svg`），同一 jar 内取对应文件；逐字节复制为 `lw*.svg`。
6. **校验**：写入后独立复核 —— XML 可解析且根元素为 `<svg>`、宽高/viewBox/颜色/path 数合理、**字节与 jar 内资源逐字节一致**（md5 对比），并检查浅色文件确实含浅色（`#6C707E` 一类）而非误取深色。
7. **实机佐证**：用 `_cache/uiref/ref_1050dp.png`（PyCharm 2026.3 实机 2x 截图）裁出左右竖条图标做对照（见 §8）。

## 2. 主表：工具窗 id → 官方图标（22 项 × 深/浅 两版）

| # | 工具窗 id | 中文名 | jar 路径 | 原始资源路径（浅色 / 深色） | 深色文件名 | 浅色文件名 | 尺寸/颜色（深 / 浅） | 备注 |
|---|---|---|---|---|---|---|---|---|
| 1 | `Project` | 项目 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/project@20x20.svg` / `…_dark.svg` | **`pwProject.svg`** | **`lwProject.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.ToolWindowProject` → `toolwindows/toolWindowProject.svg` → PlatformIconMappings: `project.svg` → expui |
| 2 | `Structure` | 结构 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/structure@20x20.svg` / `…_dark.svg` | **`pwStructure.svg`** | **`lwStructure.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.ToolWindowStructure` |
| 3 | `Bookmarks` | 书签 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/bookmarks@20x20.svg` / `…_dark.svg` | **`pwBookmarks.svg`** | **`lwBookmarks.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.ToolWindowBookmarks` |
| 4 | `Commit` | 提交 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/commit@20x20.svg` / `…_dark.svg` | **`pwCommit.svg`** | **`lwCommit.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.ToolWindowCommit` |
| 5 | `Learn` | 学习 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/learn@20x20.svg` / `…_dark.svg` | **`pwLearn.svg`** | **`lwLearn.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.Learn`；expui 同名 `learn.svg` |
| 6 | `Notifications` | 通知 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/notifications@20x20.svg` / `…_dark.svg` | **`pwNotifications.svg`** | **`lwNotifications.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | **蓝色未读圆点是运行时叠加，SVG 内没有** |
| 7 | `AIAssistant` | AI 助手 | `plugins\fullLine\lib\fullLine.jar` | `icons/expui/toolWindowChat@20x20.svg` / `…_dark.svg` | **`pwAiAssistant.svg`** | **`lwAiAssistant.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`LLMInstallerAIAssistantBrandingIcons.LogoToolWindow`；字节码证实 = `LLMIcons.ToolWindowChat`（非 AskAI 原子图标） |
| 8 | `Database` | 数据库 | `plugins\DatabaseTools\lib\modules\intellij.database.jar` | `icons/toolWindowDatabase.svg` / `…_dark.svg` | **`pwDatabase.svg`** | **`lwDatabase.svg`** | 13×13 / #AFB1B3 ; 13×13 / #6E6E6E | **旧式 13×13 图标 + 旧调色板**（非新 UI `#CED0D6/#6C707E`），无 expui @20x20 变体，详见 §7 |
| 9 | `Python Packages` | Python 软件包 | `plugins\python-ce\lib\modules\intellij.python.community.impl.jar` | `icons/com/jetbrains/pythonCore/python/expui/pythonPackages@20x20.svg` / `…_dark.svg` | **`pwPythonPackages.svg`** | **`lwPythonPackages.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`PythonIcons.Python.PythonPackages` |
| 10 | `Python Console` | Python 控制台 | `plugins\python-ce\lib\modules\intellij.python.community.impl.jar` | `…/expui/pythonConsoleToolWindow@20x20.svg` / `…_dark.svg` | **`pwPythonConsole.svg`** | **`lwPythonConsole.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`PythonIcons.Python.PythonConsoleToolWindow` |
| 11 | `Services` | 服务 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/services@20x20.svg` / `…_dark.svg` | **`pwServices.svg`** | **`lwServices.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.ToolWindowServices` |
| 12 | `Terminal` | 终端 | `plugins\terminal\lib\terminal.jar` | `icons/expui/toolwindow/terminal@20x20.svg` / `…_dark.svg` | **`pwTerminal.svg`** | **`lwTerminal.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | **20px 浅色版已确认存在**（插件 expui 目录为单数 `toolwindow/`） |
| 13 | `Problems View` | 问题 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/problems@20x20.svg` / `…_dark.svg` | **`pwProblems.svg`** | **`lwProblems.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.ToolWindowProblemsEmpty` |
| 14 | `Version Control` | 版本控制 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/vcs@20x20.svg` / `…_dark.svg` | **`pwVcs.svg`** | **`lwVcs.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.ToolWindowChanges` → 新 UI 用 `vcs.svg` |
| 15 | `TODO` | 待办 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/todo@20x20.svg` / `…_dark.svg` | **`pwTodo.svg`** | **`lwTodo.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.ToolWindowTodo` |
| 16 | `Coverage` | 覆盖率 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/coverage@20x20.svg` / `…_dark.svg` | **`pwCoverage.svg`** | **`lwCoverage.svg`** | 20×20 / #CED0D6(+1 处 #6C707E) ; 20×20 / #6C707E | 深色图内固定色元素属原图特性，未改 |
| 17 | `Endpoints` | 端点 | `plugins\microservices-plugin\lib\microservices-plugin.jar` | `icons/expui/endpoints@20x20.svg` / `…_dark.svg` | **`pwEndpoints.svg`** | **`lwEndpoints.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`MicroservicesUIIcons.ToolWindowEndpoints` |
| 18 | `SciView` | 科学视图 | `plugins\python-ce\lib\modules\intellij.python.community.impl.jar` | `…/expui/sciView@20x20.svg` / `…_dark.svg` | **`pwSciView.svg`** | **`lwSciView.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | 代码注册的工具窗（无 plugin.xml EP）；python 插件自带 expui |
| 19 | `Jupyter Variables` | Jupyter 变量 | `plugins\jupyter-plugin\lib\modules\intellij.jupyter.py.pro.jar` | `icons/expui/jupyterVariablesToolWindow@20x20.svg` / `…_dark.svg` | **`pwJupyter.svg`** | **`lwJupyter.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`JupyterPYProIcons.JupyterVariablesToolWindow` |
| 20 | `Run` | 运行 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/run@20x20.svg` / `…_dark.svg` | **`pwRun.svg`** | **`lwRun.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | 本安装无 Run 工具窗 EP（代码注册）；expui + 映射表均存在 |
| 21 | `Debug` | 调试 | `lib\intellij.platform.icons.jar` | `expui/toolwindows/debug@20x20.svg` / `…_dark.svg` | **`pwDebug.svg`** | **`lwDebug.svg`** | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AllIcons.Toolwindows.ToolWindowDebugger` |
| 22 | `PythonProcessOutput` | 进程输出 | `plugins\python-ce\lib\modules\intellij.python.processOutput.frontend.jar` | `icons/process.svg` / `icons/process_dark.svg` | **`pwPythonProcessOutput.svg`** | **`lwPythonProcessOutput.svg`** | 16×16 / #CED0D6 ; 16×16 / #6C707E | EP icon=`PythonProcessOutputFrontendIcons.Process`；**插件只有 16px，无 @20x20**；替换现有 0 字节 `console.svg` |

索引说明：`#` 为已提取序号（共 22）。`Gradle` / `Maven` / `Plots` 三行见 §3。每个图标「为什么是这个资源」的完整理由保存在 `_cache/uiref/_tools/extract_report.json`（深色）与 `light_report.json`（浅色）的 `how` / `light_entry` 字段。

## 3. 没找到 / 只有 PNG / 需要重绘

| 工具窗 id | 中文名 | 状态 | 说明与建议 |
|---|---|---|---|
| `Gradle` | Gradle | **未找到** | 本安装为 Python 版 PyCharm，`plugins/` 下**无 gradle 插件目录**；全盘仅有 `expui/fileTypes/gradle.svg`（文件类型图标），无工具窗 stripe 图标。→ 用 **`pwBuild.svg` / `lwBuild.svg`**（官方通用 Build 图标）替代，与现有 `twBuild20` 同源。 |
| `Maven` | Maven | **未找到** | 同上，全盘**无任何 maven 图标资源**（`plugins/` 下只有 maven-resolver 运行库 jar）。→ 用 **`pwBuild.svg` / `lwBuild.svg`** 替代。 |
| `Plots` | Plots（图） | **无独立图标** | Plots 是 SciView 工具窗内的标签页，2026.3 安装包中**没有 plots toolwindow 图标**（全盘 `*plot*` SVG 仅 `boxPlot.svg` / `plotly-icon.svg` 等图表类型图标）。→ 建议 **`pwSciView` / `lwSciView`** 或 **`pwDataView` / `lwDataView`**（现有代码 plots 用 `twDataView20`）。 |
| `Wordbook` | 单词本（额外发现） | **未找到（无任何变体）** | 2026.3 右竖条「单词本」是 Grazie 单词本功能；全盘搜索 jar 内 `*wordbook*` 资源为空。现有代码 `sideIcon('wordbook')` 返回 `icons/wordbook.svg`，但该文件**不存在**。→ 无官方素材，需重绘或改绑。 |

- **没有任何 PNG 被误转**：58 个目标全部为原生 SVG；安装包内少量 PNG 图标不在需求清单内，未做格式转换（避免污染）。
- `Gradle` / `Maven` 属「本安装无此功能插件」，`Plots` / `Wordbook` 属「需重绘或换绑」。

## 4. 额外提取的官方素材（替换表配套，7 对 = 14 个文件）

| 用途 | 深色文件 | 浅色文件 | jar 路径 | 原始资源路径 | 尺寸/颜色（深 / 浅） | 说明 |
|---|---|---|---|---|---|---|
| Gradle/Maven 替代（官方 Build） | **`pwBuild.svg`** | **`lwBuild.svg`** | `lib\intellij.platform.icons.jar` | `expui/toolwindows/build@20x20.svg` / `…_dark.svg` | 20×20 / #CED0D6 ; 20×20 / #6C707E | `AllIcons.Toolwindows.ToolWindowBuild` → `build.svg`；现有 `twBuild20` 同源 |
| 依赖 / 软件包（Dependencies） | **`pwDependencies.svg`** | **`lwDependencies.svg`** | `lib\intellij.platform.icons.jar` | `expui/toolwindows/dependencies@20x20.svg` / `…_dark.svg` | 20×20 / #CED0D6 ; 20×20 / #6C707E | `AllIcons.Toolwindows.Dependencies`；现有 `twDeps20` 同源 |
| 数据视图 Data View | **`pwDataView.svg`** | **`lwDataView.svg`** | `lib\intellij.platform.icons.jar` | `expui/toolwindows/toolWindowDataView@20x20.svg` / `…_dark.svg` | 20×20 / #CED0D6 ; 20×20 / #6C707E | `AllIcons.Toolwindows.ToolWindowDataView`；现有 `twDataView20` 同源 |
| 变量视图 Variable View | **`pwVariableView.svg`** | **`lwVariableView.svg`** | `lib\intellij.platform.icons.jar` | `expui/toolwindows/toolWindowVariableView@20x20.svg` / `…_dark.svg` | 20×20 / #CED0D6 ; 20×20 / #6C707E | `AllIcons.Toolwindows.ToolWindowVariableView`；现有 `twVarView20` 同源 |
| 平台 Ask AI 工具窗 | **`pwAskAi.svg`** | **`lwAskAi.svg`** | `lib\intellij.platform.icons.jar` | `expui/toolwindows/toolWindowAskAI@20x20.svg` / `…_dark.svg` | 20×20 / #CED0D6 ; 20×20 / #6C707E | 现有 `twAi20` 即其浅色版 |
| 实机「智能体会话」（air.threads） | **`pwAiSessions.svg`** | **`lwAiSessions.svg`** | `plugins\air-plugin\lib\modules\intellij.air.frontend.session.toolwindow.jar` | `icons/air@20x20.svg` / `…_dark.svg` | 20×20 / #CED0D6 ; 20×20 / #6C707E | EP icon=`AirFrontendSessionToolwindowIcons.Air`；与 2026.3 实机截图左竖条第二项同形 |
| 「更多」⋮（More） | **`pwMore.svg`** | **`lwMore.svg`** | `lib\intellij.platform.icons.jar` | `expui/toolwindows/toolWindowOverflow@20x20.svg` / `…_dark.svg` | 20×20 / #CED0D6 ; 20×20 / #6C707E | expui 无 20px `moreVertical`，用官方 20px 三点「Overflow」成对替代；现有 `moreVertical20.svg` 为自绘 |

## 5. `tw*` → `lw*` / `pw*` 替换建议（供 Lead 改代码）

**背景**：现有 **30 个** `tw*.svg` 全部是**浅色主题**版本（`#6C707E`；`twDatabase20` 为 `#6E6E6E` 13×13），且与 jar 内资源**无字节匹配**（属此前自绘/改写件）。现在每个工具窗都有官方**浅色 `lw*` + 深色 `pw*`** 一对；按当前主题各挂一份即可（`#26282C` 深底 → `pw*`；浅底 → `lw*`）。

### 5.1 按文件（30 个 `tw*.svg` 全部有建议）

| 现有文件 | 对应工具窗 | 浅色主题用 | 深色主题用 | 说明 |
|---|---|---|---|---|
| `twProject.svg` (16px) | 项目 | **`lwProject.svg`** | **`pwProject.svg`** | 官方 20px 成对版 |
| `twProject20.svg` (20px) | 项目（竖条实际使用） | **`lwProject.svg`** | **`pwProject.svg`** | |
| `twStructure.svg` (16px) | 结构 | **`lwStructure.svg`** | **`pwStructure.svg`** | |
| `twStructure20.svg` (20px) | 结构（竖条实际使用） | **`lwStructure.svg`** | **`pwStructure.svg`** | |
| `twBookmarks20.svg` (20px) | 书签 | **`lwBookmarks.svg`** | **`pwBookmarks.svg`** | |
| `twCommit.svg` (16px) | 提交 | **`lwCommit.svg`** | **`pwCommit.svg`** | |
| `twCommit20.svg` (20px) | 提交（竖条实际使用） | **`lwCommit.svg`** | **`pwCommit.svg`** | |
| `twLearn.svg` (16px) | 学习 | **`lwLearn.svg`** | **`pwLearn.svg`** | |
| `twLearn20.svg` (20px) | 学习（竖条实际使用） | **`lwLearn.svg`** | **`pwLearn.svg`** | |
| `twNotifications.svg` (16px) | 通知 | **`lwNotifications.svg`** | **`pwNotifications.svg`** | 蓝点需 UI 层叠加 |
| `twNotifications20.svg` (20px) | 通知（竖条实际使用） | **`lwNotifications.svg`** | **`pwNotifications.svg`** | |
| `twAi20.svg` (20px) | AI 对话 `aiChat` | **`lwAiAssistant.svg`** | **`pwAiAssistant.svg`** | 现图实为 Ask AI 原子图标；备选 `lwAskAi/lwAiSessions` |
| `twDatabase20.svg` (13px) | 数据库 | **`lwDatabase.svg`** | **`pwDatabase.svg`** | 13×13 旧调色板，详见 §7 |
| `twBuild20.svg` (20px) | Gradle / Maven | **`lwBuild.svg`** | **`pwBuild.svg`** | 本安装无 Gradle/Maven 插件 |
| `twDataView20.svg` (20px) | Plots 数据视图 | **`lwDataView.svg`** | **`pwDataView.svg`** | 亦可换 SciView 对 |
| `twDeps20.svg` (20px) | 软件包 `packages` | **`lwDependencies.svg`** | **`pwDependencies.svg`** | 或换 PythonPackages 对 |
| `twServices.svg` (16px) | 服务 | **`lwServices.svg`** | **`pwServices.svg`** | |
| `twServices20.svg` (20px) | 服务（竖条实际使用） | **`lwServices.svg`** | **`pwServices.svg`** | |
| `twTerminal20.svg` (20px) | 终端 | **`lwTerminal.svg`** | **`pwTerminal.svg`** | ⚠ 代码引用的是不存在的 `twTerminal.svg`，改用本对可修复 |
| `twProblems.svg` (16px) | 问题 | **`lwProblems.svg`** | **`pwProblems.svg`** | |
| `twProblems20.svg` (20px) | 问题（竖条实际使用） | **`lwProblems.svg`** | **`pwProblems.svg`** | |
| `twVcs.svg` (16px) | 版本控制 | **`lwVcs.svg`** | **`pwVcs.svg`** | |
| `twVcs20.svg` (20px) | 版本控制（竖条实际使用） | **`lwVcs.svg`** | **`pwVcs.svg`** | |
| `twRun.svg` (16px) | 运行（默认） | **`lwRun.svg`** | **`pwRun.svg`** | |
| `twRun20.svg` (20px) | 运行（竖条默认） | **`lwRun.svg`** | **`pwRun.svg`** | |
| `twDebug.svg` (16px) | 调试 | **`lwDebug.svg`** | **`pwDebug.svg`** | |
| `twDebug20.svg` (20px) | 调试（竖条实际使用） | **`lwDebug.svg`** | **`pwDebug.svg`** | |
| `twTodo20.svg` (20px) | 待办 | **`lwTodo.svg`** | **`pwTodo.svg`** | |
| `twCoverage20.svg` (20px) | 覆盖率 | **`lwCoverage.svg`** | **`pwCoverage.svg`** | |
| `twVarView20.svg` (20px) | 变量视图 / Jupyter 变量 | **`lwVariableView.svg`** | **`pwVariableView.svg`** | 若语义是 Jupyter 变量可换 Jupyter 对 |

### 5.2 按 `Index.ets sideIcon()` 的 kind（最可直接照改）

见 §6 的完整对照表（含每个 kind 的深/浅两版与缺失说明）。

## 6. kind → 深色 / 浅色 图标完整对照表（Lead 要的那张表）

`Index.ets sideIcon(kind)` 现有各 kind 对应关系与建议（同一工具窗除特别说明外均取自 §2/§4 的官方成对文件）：

| kind | 工具窗 | 深色主题文件 | 浅色主题文件 | 说明 |
|---|---|---|---|---|
| `project` | 项目 | `pwProject.svg` | `lwProject.svg` | |
| `structure` | 结构 | `pwStructure.svg` | `lwStructure.svg` | |
| `bookmarks` | 书签 | `pwBookmarks.svg` | `lwBookmarks.svg` | |
| `commit` | 提交 | `pwCommit.svg` | `lwCommit.svg` | |
| `learn` | 学习 | `pwLearn.svg` | `lwLearn.svg` | |
| `notifications` | 通知 | `pwNotifications.svg` | `lwNotifications.svg` | 蓝点运行时叠加 |
| `aiChat` | AI 对话 | `pwAiAssistant.svg` | `lwAiAssistant.svg` | 备选：`pwAskAi/lwAskAi`（Ask AI 语义）、`pwAiSessions/lwAiSessions`（实机「智能体会话」） |
| `database` | 数据库 | `pwDatabase.svg` | `lwDatabase.svg` | 13×13 旧调色板（§7） |
| `gradle` | Gradle | `pwBuild.svg` | `lwBuild.svg` | 本安装无 Gradle 图标 |
| `maven` | Maven | `pwBuild.svg` | `lwBuild.svg` | 本安装无 Maven 图标 |
| `plots` | Plots | `pwDataView.svg` | `lwDataView.svg` | 备选：`pwSciView/lwSciView` |
| `packages` | 软件包 | `pwDependencies.svg` | `lwDependencies.svg` | 备选：`pwPythonPackages/lwPythonPackages` |
| `services` | 服务 | `pwServices.svg` | `lwServices.svg` | |
| `terminal` | 终端 | `pwTerminal.svg` | `lwTerminal.svg` | 修复现有缺图 |
| `problems` | 问题 | `pwProblems.svg` | `lwProblems.svg` | |
| `vcs` | 版本控制 | `pwVcs.svg` | `lwVcs.svg` | |
| `run`（默认分支/其它 kind） | 运行 | `pwRun.svg` | `lwRun.svg` | |
| `pythonConsole` | Python 控制台 | `pwPythonConsole.svg` | `lwPythonConsole.svg` | 替换现有自绘 `pyConsole.svg` |
| `processOutput` | 进程输出 | `pwPythonProcessOutput.svg` | `lwPythonProcessOutput.svg` | 替换现有 **0 字节 `console.svg`**；16×16 |
| `more` | 更多 ⋮ | `pwMore.svg` | `lwMore.svg` | 现有 `moreVertical20.svg` 为自绘浅色，深色主题可换 `pwMore.svg` |
| `wordbook` | 单词本 | **无** | **无** | jar 内无官方素材；现有 `icons/wordbook.svg` 也不存在 → 需重绘/换绑 |

**缺浅色版的 kind**：只有 `wordbook`（官方素材整体缺失，深浅都没有）。其余 20 个 kind **全部有成对深浅文件**；`more` 的深色版为本次补充提取（expui 无 20px 竖向 more，用官方 20px 三点 Overflow 替代）。

## 7. 单色 / 特殊颜色说明（Lead 点名的第 4 点）

1. **Database（唯一「旧调色板」特例）**：插件只提供 **13×13** 旧式图标，浅色 `#6E6E6E` / 深色 `#AFB1B3`，与新 UI 调色板（`#6C707E` / `#CED0D6`）不是同一套灰。两版**都已提取**（`lwDatabase.svg` / `pwDatabase.svg`），可按主题各挂一份；若在意与新 UI 其它图标的一致性，可考虑统一到 `#6C707E/#CED0D6`（需改色，本次遵守「不改图标内容」未做）。
2. **processOutput**：插件只有 **16×16**（`process.svg` / `process_dark.svg`），**没有 20×20 变体**；深浅两版已提取。
3. **Terminal**：浅色 20px 版 `icons/expui/toolwindow/terminal@20x20.svg` **确认存在**（`lwTerminal.svg`，20×20 `#6C707E`）；现有 rawfile 里 `terminal.svg` 是 16px 自绘件，与 jar 无字节匹配。
4. **Coverage**：深色版 `pwCoverage.svg` 内仍有 **1 处固定 `#6C707E`** 元素（官方 dark 原图如此）；浅色版 `lwCoverage.svg` 全部 `#6C707E`。
5. **Notifications**：SVG 本身是单色钟形，**蓝色未读点**在 PyCharm 里是运行时叠加，图标内不含。
6. **其他图标不存在「只有单色」问题**：22 个需求图标 + 7 对额外素材全部在 jar 内找到浅/深两份，无需二选一。

## 8. 校验记录与实机佐证

**58/58 通过**：XML 可解析、根元素 `<svg>`、宽高/viewBox 合法、含 path、**与 jar 内字节完全一致**（未做任何改写）；浅色文件颜色检查全部命中浅色系。

- **深色 29 个**：20×20 `#CED0D6` ×26（含 More）、13×13 `#AFB1B3` ×1（Database）、16×16 `#CED0D6` ×1（PythonProcessOutput）、20×20 含 1 处 `#6C707E` ×1（Coverage）。
- **浅色 29 个**：20×20 `#6C707E` ×26（含 More）、13×13 `#6E6E6E` ×1（Database）、16×16 `#6C707E` ×1（PythonProcessOutput）。

**实机截图对照**（`_cache/uiref/`，由 task-6 的 PyCharm 2026.3 实机截图裁切放大）：

- `_icon_ref_contactsheet.png`：11 个竖条图标放大对照（project / ai-session / structure / pyconsole / services / terminal / problems / vcs / notifications / database / packages）。
- `_icon_ref_leftstripe.png` / `_icon_ref_rightstripe.png`：左/右竖条整体放大图。
- 实测：竖条背景 `#26282C`，图标笔画亮色约 `#C3C5CB`（深色系），图标绘制盒 20dp、字形约 16dp —— 与 `@20x20_dark` 变体一致；截图里「智能体会话」图标与 `pwAiSessions.svg`（air.svg）同形。

## 9. 复现方式（脚本都在 `_cache/uiref/_tools/`）

- `parse_class.py`：JVM class 常量池 + `<clinit>` 解析，字段 → 资源路径。
- `extract_icons.py`：深色 `pw*` 抽取 + 校验，产出 `extract_report.json`。
- `extract_light_icons.py`：由深色路径推导浅色路径，抽取 `lw*` + 校验，产出 `light_report.json`。
- `extract_more.py`：More 深/浅成对补充。
- `verify_icons.py` / `check_existing.py`：二次独立复核（字节一致性 / XML / 尺寸颜色 / 既有图标来源比对 / 代码引用缺图检查）。
- `scan_stripe.py` / `sample_colors2.py` / `contactsheet2.py`：实机截图颜色采样与图标裁切对照。

> 本文件为分析文档；未修改任何 `.ets` / `.json` / 构建配置 / 既有图标文件，未构建、未 commit。
