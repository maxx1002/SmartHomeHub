# 智居中枢 · SmartHomeHub

> 《移动应用开发基础》期末大作业 · **主题三：智能场景规则编排与交互仿真系统**
> 一款基于 HarmonyOS（ArkTS + ArkUI）的**智能家居总控 App**：13 台设备、4 个情景模式、8 条内置自动化规则，规则引擎真实求值、自动联动、状态持久化。

| 项目信息 | 内容 |
| --- | --- |
| 作品名称 | 智居中枢（SmartHomeHub） |
| 选题方向 | 主题三 · 智能场景规则编排与交互仿真系统 |
| 开发形式 | 个人独立完成 |
| 作者 | 马兴翔 · 20230105207 · 24物联1班 |
| 学院 / 专业 | 信息工程学院 / 物联网工程 |
| 指导教师 | 王旗 |
| bundleName | com.sqxy.homehub |
| 版本 | 1.0.0（versionCode 1000000） |
| GitHub 仓库 | https://github.com/maxx1002/SmartHomeHub |
| 提交账号 | maxx1002 |

---

## 一、项目介绍

真实的智能家居 App 里，"开灯"只是最浅的一层，真正决定体验的是**规则**：温度高了自动开空调、天黑了自动补光、离家了自动断电。本项目把这条主线做成一个可以**被看见、被配置、被验证**的总控系统：

- 首页是**全屋总控台**：环境实时读数、情景模式一键执行、分房间筛选设备、逐台开关与调光；
- 中间层是**规则引擎**：把"当…则…"的条件—动作模型完整落地，支持 6 种条件、6 种动作、全部满足/任一满足两种匹配方式、优先级、冷却时间、联动层级限制（防死循环）；
- 上层是**环境仿真**：用 Mock 传感器数据模拟真实环境变化（温度、湿度、光照、PM2.5、人体存在），手动注入或自动漂移，实时驱动规则判定，**规则命中的过程与结果都会写入事件日志**，让"自动联动"这件事可被观察、可被解释。

一句话概括：**不只是"能控制设备"，而是"设备会因为环境自己动起来，并且每一步都有记账"。**

---

## 二、功能说明

### 1. 总控台（首页）
- 家庭名称、当前时间、室内温度湿度与舒适度评级（舒适 / 偏热 / 偏冷 / 干燥 / 潮湿）；
- 顶部三张统计卡：在线设备数、今日能耗（kWh）、规则联动次数；
- 情景模式横向卡片流，点击「执行」立即下发整套动作；
- 房间筛选胶囊（全部 / 客厅 / 主卧 / 书房 / 厨房 / 阳台），双列设备卡片，卡片上直接开关，点名称进入详情页；
- 底部五宫格导航（总控 / 规则 / 仿真 / 日志 / 设置）。

### 2. 设备详情
- 设备大图标、状态描述、总开关；
- 按设备类型动态渲染可调参数：灯光（亮度 / 色温）、空调（目标温度 / 风速档位）、窗帘（开合度）、插座与风扇（开关 / 档位）；
- 设备档案：设备编号、所属房间、今日能耗、累计运行分钟、最近更新时间；
- 支持设备重命名并即时持久化。

### 3. 情景模式
- 内置 4 套：回家模式、离家模式、观影模式、睡眠模式；
- 支持新建、重命名、删除自定义情景；
- 情景编辑器：为情景增删动作（开关设备、设定亮度 / 温度 / 开合度、延时关闭、调用其它情景），动作列表实时预览为中文句式；
- 执行情景后自动触发一次规则求值，实现"情景 → 规则 → 设备"的二级联动。

### 4. 规则引擎
- 8 条内置规则开箱即用，规则卡片展示"当 / 则"中文句式、触发次数、最近触发时间；
- 每条规则可独立启停、立即手动执行、编辑、删除；
- 顶部说明卡解释求值顺序与冷却机制。

### 5. 规则编辑（核心页面）
- 规则名称、匹配方式（全部满足 / 任一满足）；
- 条件构造器五种类型：传感器阈值（温度 / 湿度 / 光照 / PM2.5 + 高于 / 低于 / 等于 + 阈值滑块）、设备状态、时间段（支持 22:00–06:00 跨零点）、人体存在、场景激活；
- 动作构造器：设置温度、开关设备、设亮度、设开合度、执行场景、延时关闭（含秒数）；
- 保存前校验：名称非空、至少 1 个条件、至少 1 个动作、目标设备必须存在，错误以内联提示呈现。

### 6. 环境仿真
- 六宫格实时读数：温度、湿度、光照、PM2.5、人体存在、更新时间；
- 四条滑块手动注入环境参数，"注入环境并触发规则"一步完成"造数据 → 求值 → 落日志"；
- 一键极端场景："高温突发""空气变差""回南天潮湿""深夜无人"，用于快速验证规则；
- 自动仿真开关与速度倍率，按 3 秒周期让环境值随机漂移；
- 页面底部滚动展示最新事件流，规则命中行高亮。

### 7. 事件日志
- 五级分类（设备 / 规则 / 场景 / 系统），可按类型筛选；
- 时间倒序、最多保留 200 条，支持一键清空；
- 每条记录都带来源（设备名或规则名）与动作细节，是规则引擎运行过程的"黑匣子"。

### 8. 数据统计
- 今日总能耗、设备在线率；
- 能耗 TOP5 与规则触发 TOP5 横向条形排行。

### 9. 设置
- 家庭名称、自动仿真开关、仿真速度、通知开关；
- 关于卡片：版本、作者、课程信息；
- 恢复出厂设置（清空偏好并重建内置数据）。

---

## 三、界面与运行截图

> 以下截图均为在 **DevEco Studio 本地模拟器（Huawei_Phone，HarmonyOS 5.0.5(17)，x86_64，1260×2720）** 上安装 `entry-default-unsigned.hap` 后实际运行截取，非设计稿。
> 安装与启动命令见「七、运行方式 · 方式三」，完整操作过程见 `docs/recording/demo.mp4`。

| 页面 | 模拟器实拍 |
| --- | --- |
| 总控台首页 | ![](docs/screenshots/01-总控台首页.png) |
| 设备详情 | ![](docs/screenshots/02-设备详情页.png) |
| 场景管理 | ![](docs/screenshots/08-场景管理.png) |
| 规则引擎 | ![](docs/screenshots/03-规则引擎.png) |
| 规则编辑 | ![](docs/screenshots/04-规则编辑.png) |
| 环境仿真 | ![](docs/screenshots/05-环境仿真.png) |
| 事件日志 | ![](docs/screenshots/06-事件日志.png) |
| 数据统计 | ![](docs/screenshots/07-数据统计.png) |
| 设置 | ![](docs/screenshots/09-设置页.png) |

持久化验证：执行「观影模式」（主灯 8%、窗帘关闭、空调 25℃、影音插座开启）后强制结束进程并重新启动，状态完整还原：

![](docs/screenshots/10-重启后状态恢复.png)

系统架构图：![](docs/screenshots/00-系统架构图.png)

---

## 四、技术方案

### 4.1 分层架构

```
┌──────────────────────────────────────────────────────────┐
│  表现层  pages/ (9 个页面) + components/ (10 个自定义组件)   │
│  Index · DeviceDetail · Scenes · Rules · RuleEdit         │
│  Simulation · Logs · Stats · Settings                     │
├──────────────────────────────────────────────────────────┤
│  状态同步  AppStorage('revision') + @StorageLink/@Watch    │
├──────────────────────────────────────────────────────────┤
│  业务层  service/                                         │
│  HomeRepository（唯一数据源 / 门面）                        │
│  RuleEngine（纯函数条件判定）  RuleFormatter（中文句式）      │
│  SimulatorService（环境漂移定时器）                         │
├──────────────────────────────────────────────────────────┤
│  模型层  model/ Device · Rule · Scene · Sensor · Log …     │
│  实体类自带 toDto()/fromDto()，业务逻辑内聚在对象内部         │
├──────────────────────────────────────────────────────────┤
│  持久层  service/StorageService → @kit.ArkData Preferences │
└──────────────────────────────────────────────────────────┘
```

依赖方向自上而下单向，页面不直接读偏好、模型不反向依赖页面，保证可测试、可替换。

### 4.2 规则引擎设计

- **条件判定与状态修改分离**：`RuleEngine.evaluate()` 是纯函数，只读 `EngineContext`（设备快照 + 传感器快照 + 激活场景 + 当前时间），不产生副作用，因此可以用固定输入反复验证；
- **求值流程**：`evaluateRules(source)` → 过滤启用规则 → 按 `priority` 降序排序 → `canFire()` 冷却校验 → 条件判定 → 命中则 `markFired()`、写日志、`executeActions()`；
- **防死循环**：动作里可以"执行场景"，场景又可能触发规则，因此用 `depth` 参数限制联动层级（`MAX_RULE_DEPTH = 3`），超限写系统日志并中止；
- **跨零点时间段**：`startMinute > endMinute` 时判定为 `≥ start || ≤ end`。

### 4.3 数据持久化

- 存储介质：`@kit.ArkData` 的 `preferences`，store 名 `smart_home_store`，单键 `home_state_v1`；
- 存储形态：整份应用状态的 JSON（`version` / `devices` / `rules` / `scenes` / `logs` / `sensor` / `settings` / `activeSceneIds`），带 `STATE_VERSION` 便于后续升级迁移；
- 写入策略：`schedulePersist()` 做 400 ms 防抖，避免拖滑块时高频落盘；退出与关键操作调用 `persistNow()` 立即 flush；
- 恢复：`EntryAbility.onCreate` 中 `HomeRepository.init(context)` 读取 → 反序列化 → 缺失字段回填内置种子数据，因此**冷启动后设备状态、规则启停、情景自定义、日志全部还原**。

### 4.4 跨页面状态同步

页面各自持有 `@State` 数组用于渲染，数据变更后 `HomeRepository.bump()` 递增 `AppStorage` 中的 `revision`；所有数据页用 `@StorageLink('revision') @Watch('onDataChanged')` 监听，变化时重新 `sync()` 赋新数组引用，触发 ArkUI 重绘。相比让页面直接持有可变实体，这种"仓库单写、页面只读"的方式避免了多处状态不一致。

---

## 五、目录结构

```
SmartHomeHub/
├─ AppScope/                              # 应用级配置与图标
├─ entry/
│  └─ src/main/
│     ├─ ets/
│     │  ├─ entryability/EntryAbility.ets  # 入口：初始化仓库、启动仿真、加载首页
│     │  ├─ common/                        # 常量、色板、日期/ID 工具
│     │  ├─ model/                         # 7 个模型文件（设备/规则/场景/传感器/日志/房间/设置）
│     │  ├─ service/                       # 仓库、规则引擎、句式格式化、仿真器、偏好存储
│     │  ├─ components/                    # 10 个自定义组件
│     │  └─ pages/                         # 9 个页面
│     ├─ resources/                        # 字符串、颜色、图标、路由表
│     └─ module.json5
├─ docs/
│  ├─ 需求说明书.md                        # 软件需求说明书
│  ├─ 测试用例与结果.md                    # 规则引擎 22 条用例与执行结果
│  ├─ screenshots/                         # 模拟器实拍界面截图 + 系统架构图
│  └─ recording/demo.mp4                   # 模拟器实跑录屏（1 分 49 秒）
├─ test/                                   # 规则引擎单元验证脚本与用例（可一键复现）
├─ build-profile.json5 · oh-package.json5 · hvigorfile.ts
└─ README.md
```

### 5.1 规则引擎单元验证

规则判定与状态修改解耦，因此可以脱离 UI 独立验证：

```powershell
.\test\run-tests.ps1     # 输出 TOTAL=22 PASSED=22 FAILED=0
```

脚本会把 `RuleEngine.ets` 等真实源码复制到临时目录编译为 JS 后执行用例，详见 `docs/测试用例与结果.md`。

---

## 六、开发环境

| 项目 | 版本 |
| --- | --- |
| 操作系统 | Windows 11 |
| IDE | DevEco Studio 5.0.13.240 |
| SDK | HarmonyOS 5.0.5.165（API 17，Compatible SDK 5.0.5） |
| 构建工具 | hvigor 5.17.6 + hvigor-ohos-plugin |
| 语言 | ArkTS（Stage 模型） |
| UI | ArkUI 声明式范式 + 自定义组件 |
| 数据 | @kit.ArkData Preferences |
| Node | 18.20.1（IDE 内置） |
| 运行设备 | DevEco 本地模拟器 Huawei_Phone（HarmonyOS 5.0.5(17) / API 17，x86_64，520dpi，1260×2720，RAM 4 GB） |

---

## 七、运行方式

### 方式一：DevEco Studio（推荐）

1. DevEco Studio → `File > Open`，选择本仓库根目录 `SmartHomeHub`；
2. 首次打开等待 `Sync` 完成（会自动按 `oh-package.json5` 补齐依赖）；
3. 连接真机（HarmonyOS 5.0+，开启开发者模式与 USB 调试）或启动模拟器；
4. 选择 `entry` 模块，点击 ▶ Run；
5. 首次启动会自动生成 13 台设备、4 个情景、8 条规则的种子数据并写入偏好存储。

> 若在 IDE 内 `Sync` 报找不到本地 hvigor 依赖，请检查 `hvigor/hvigor-config.json5` 中 `@ohos/hvigor` 与 `@ohos/hvigor-ohos-plugin` 的 `file:` 路径是否与本机 DevEco Studio 安装路径一致，改成自己的路径即可。

### 方式二：命令行构建 HAP

```powershell
$env:DEVECO_SDK_HOME = "C:\Program Files\Huawei\DevEco Studio\sdk"
$env:NODE_HOME      = "C:\Program Files\Huawei\DevEco Studio\tools\node"
$env:PATH = "$env:NODE_HOME;" + $env:PATH
.\hvigorw.bat assembleHap --mode module -p product=default -p buildMode=debug --no-daemon
```

产物：`entry/build/default/outputs/default/entry-default-unsigned.hap`（未签名，约 937 KB）；签名后可用 `hdc install` 安装。

### 方式三：命令行安装到本地模拟器（本仓库实测路径）

```powershell
# 1. 启动模拟器（等价于 DevEco 设备管理器里的 ▶）
& "C:\Program Files\Huawei\DevEco Studio\tools\emulator\Emulator.exe" `
  -hvd Huawei_Phone -path D:/harmonyOS -imageRoot D:/harmonyOS/sdk

# 2. 等待启动完成（日志出现 Guest OS Boot Completed），确认设备在线
$hdc = "C:\Program Files\Huawei\DevEco Studio\sdk\default\openharmony\toolchains\hdc.exe"
& $hdc list targets          # 输出 127.0.0.1:5555

# 3. 安装并启动
& $hdc install entry/build/default/outputs/default/entry-default-unsigned.hap
& $hdc shell "aa start -a EntryAbility -b com.sqxy.homehub"

# 4. 截图取证（可选）
& $hdc shell "snapshot_display -f /data/local/tmp/shot.jpeg"
& $hdc file recv /data/local/tmp/shot.jpeg ./shot.jpeg
```

> 实测说明：本机模拟器镜像对未签名 HAP 不做强制校验，`hdc install` 可直接安装成功；若在真机上安装，需要先用 DevEco 的自动签名（`File > Project Structure > Signing Configs`）生成带调试证书的已签名包。

---

## 八、内置数据（Mock）

**13 台设备**：客厅主灯、氛围灯带、客厅空调、客厅窗帘、影音插座、主卧吸顶灯、主卧加湿器、智能门锁、书房台灯、书房净化器、厨房插座、阳台换气扇、环境传感器。

**4 个情景**：回家模式（6 动作）、离家模式（6 动作）、观影模式（5 动作）、睡眠模式（7 动作）。

**8 条内置规则**：

| 规则 | 条件 | 动作 | 优先级 / 冷却 |
| --- | --- | --- | --- |
| 高温自动制冷 | 温度 > 28℃ | 开客厅空调、设为 24℃ | 6 / 300s |
| 干燥自动加湿 | 湿度 < 35% | 开主卧加湿器 | 5 / 300s |
| 夜间起夜柔光 | 01:00–05:00 且 有人在家 | 开书房台灯、亮度 12% | 8 / 600s |
| 离家自动断电 | 场景「离家模式」激活 | 关客厅主灯/灯带/厨房插座/阳台换气扇 | 9 / 60s |
| 傍晚自动补光 | 光照 < 40lx 且 18:00–23:00 | 开氛围灯带、亮度 45% | 4 / 120s |
| 观影氛围联动 | 场景「观影模式」激活 | 主灯 8%、窗帘 0%、空调 25℃ | 7 / 60s |
| 空气变差自动净化 | PM2.5 > 75 | 开书房净化器 | 5 / 600s |
| 回家自动迎宾 | 场景「回家模式」激活 | 主灯 85%、空调 26℃、关影音插座 | 7 / 60s |

---

## 九、运行录屏

- 录屏文件：`docs/recording/demo.mp4`（时长 1 分 49 秒，720×1554，约 2.5 MB）
- 录制环境：DevEco Studio 本地模拟器 `Huawei_Phone`（HarmonyOS 5.0.5(17)，x86_64），应用为 `entry-default-unsigned.hap` 直接安装运行
- 录制方式：模拟器镜像不提供系统级屏幕录制，因此用 `hdc shell snapshot_display` 按约 4 帧/秒逐帧抓取设备真实画面，再用 ffmpeg 按原始时长合成为 MP4；画面内容为应用真实运行过程，未做任何后期加工

| 时间点 | 操作 | 现象 |
| --- | --- | --- |
| 0:00 | 冷启动 App | 首页显示 13 台设备、环境读数与三张统计卡，日志记录「初始化 / 应用启动 / 默认场景已激活」 |
| 0:13 | 进入「客厅主灯」详情，拖动亮度到 39% | 滑块与卡片副标题同步变化，状态即时写入 |
| 0:27 | 场景管理页点「观影模式」的「执行」 | 主灯降到 8%、窗帘关闭、空调 25℃、影音插座开启，返回首页可见全部生效 |
| 0:45 | 规则引擎页停用/启用「干燥自动加湿」，打开「高温自动制冷」的编辑页 | 开关即时生效；编辑页还原出 1 个条件与 2 个动作的完整配置 |
| 1:04 | 环境仿真页点「高温突发」 | 环境读数跳变到 30.4℃、评级变「偏热」，规则命中并写入日志 |
| 1:12 | 打开事件日志 / 数据统计 / 设置 | 规则与设备记录按时间倒序；能耗 TOP5 与规则触发排行；数据管理面板显示 13 设备 / 8 规则 / 4 场景 |
| 1:33 | 强制结束进程后重新进入 | 设备状态、激活场景、规则启停全部还原（持久化验证） |

---

## 十、说明

- 本项目所有设备与环境数据均为 Mock，不连接真实硬件；但**条件判定、状态更新、规则执行、数据持久化均为真实实现**，不存在写死的假结果；
- 规则引擎的条件求值逻辑集中在 `RuleEngine.ets`，可脱离 UI 单独验证（见个人报告中的模块测试章节）；
- 仅用于课程学习与考核，未用于任何商业用途。
