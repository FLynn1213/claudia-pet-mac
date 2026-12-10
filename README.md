# claudia-pet

<img src="icon/AppIcon.png" width="144" alt="claudia 抱着 Clawd 的图标">

claudia-pet 是一个 Windows 上的 Claude 桌宠（也有 Linux 版，见 [linux/README.md](linux/README.md)）。桌宠的名字叫 claudia，她待在 Claude 桌面端的窗口里（也可以放到桌面上），跟着 Claude Code 的工作状态做动作，陪你聊天、写代码。

本项目基于 [CrossPet](https://github.com/lokicorvus/crosspet)（lokicorvus）修改而来，并参考了 [dsh-pet](https://github.com/PC2005-cloud/dsh-pet)（PC2005-cloud）。代码、立绘、图标各自的来源和授权写在本文末尾的「来源与授权」和 [NOTICE.md](NOTICE.md) 里。这是非官方同人项目，与 Anthropic 无关。

> **关于这个仓库（macOS 版）**
>
> 这里是 [kirito1207/claudia-pet](https://github.com/kirito1207/claudia-pet) 的 fork，在原项目 0.4.2 的基础上加了一个 **macOS 外壳**（`mac/` 目录，Swift + AppKit + WKWebView），让 claudia 也能在 Mac 上用。
>
> - 除了 `mac/` 目录和这一段说明，网页、立绘、Claude Code 插件、Windows 和 Linux 外壳都是原作者的内容，**没有改动**。下文的功能介绍、操作说明、来源与授权都是原项目的原文，讲的是 Windows 版。
> - mac 版做了哪些、和 Windows 版有什么不同，见 [mac/README.md](mac/README.md)。
>
> **在 Mac 上安装**（需要 macOS 12 以上和 Xcode 命令行工具 `xcode-select --install`，不用装完整 Xcode）：
>
> ```bash
> git clone https://github.com/FLynn1213/claudia-pet-mac.git ~/claudia-pet   # 放在以后不会挪动的地方
> cd ~/claudia-pet && sh mac/install.sh --connect
> ```
>
> 会编译、启动，并接入 Claude Code 插件和 Claude 桌面端（MCP）；完全退出 Claude 再打开后生效。卸载：`sh mac/uninstall.sh`（加 `--keep-data` 保留设置）。
>
> **下文在 Mac 上不一样的地方**：「安装」「卸载」两节是 Windows 的（Mac 用上面的命令）；托盘图标 = 菜单栏图标；快捷键是 ⌃⌥P / ⌃⌥H；没有多开；系统通知是 macOS 通知；数据同样在 `~/.claudia`。另外 Mac 版多了一个 Chat 模式（非 Code）下的回复动画，要辅助功能权限，见 mac/README。
> - mac 版的问题请在本仓库提 Issue，不要去原项目那边报。
> - 感谢原作者 kirito1207，以及 CrossPet、dsh-pet、aboutme-pets 的作者们。授权照原样沿用：代码 MIT，立绘和图标 CC BY-NC-SA 4.0（**不能商用**）。

## 她会做什么

- **跟着 Claude 窗口**：在 Claude 窗口上方一层，不置顶，别的窗口能盖住她；Claude 最小化时她跟着藏起来，Claude 关掉后她也退出，下次打开 Claude 再出来。
- **也可以待在桌面上，还能多开**：每一只可以选待在 Claude 窗口里还是桌面上；最多同时开 5 只，各有各的名字、大小和位置，闲着时各做各的动作（见下文「待在哪和多开」）。
- **跟着 Claude Code 干活**：你发消息、她思考、读文件、写代码、跑命令、上网查、派子任务、压缩上下文、等你回答、完成、出错，各有一套动作和台词。好几个 Code 会话同时干活时，她身边会出现每个会话的小卡片。
- **显示额度**：名牌下面显示 Claude 的 5 小时 / 每周剩余额度，可选文字或额度条。
- **可以拖、可以扔**：按住拖动时带弹性地跟着鼠标，快速松手能把她扔出去，碰到窗口边会反弹、落地会滑一段。
- **会被摸、会生气**：单击摸头；按住来回晃她会头晕、不耐烦，晃久了会红温赌气，要摸头哄回来。
- **闲着也有事做**：随机哼歌、伸懒腰、打哈欠、抱 Clawd，闲久了会睡着；每个时段第一次见面打招呼，节日换节日装扮。
- **任务通知**：一轮工作完成或出错、需要你授权或回答时，可以弹 Windows 通知。

## 怎么操作她

| 操作 | 效果 |
|---|---|
| 左键单击 | 摸摸头。先轻轻 Q 弹一下，再演「被摸头」；生气时单击就是在哄她（见下文「情绪」）；睡着时单击会把她叫醒 |
| 按住左键拖动 | 带弹性地跟着鼠标走，只能在 Claude 窗口里活动；拖到窗口外松手会被推回来 |
| 拖动中快速松手 | 把她扔出去：按松手时的速度飞，受重力下落，碰到窗口边反弹，落地后横向滑行减速 |
| 拖动中轻轻松手 | 停在当前位置 |
| 按住来回快速晃 | 积攒「红温值」，停稳约 1 秒后才做反应（见下文「情绪」） |
| 右键 | 打开菜单：摸摸头、戳一下、动作、多开和位置…、设置…、回到默认位置、暂时隐藏、退出 claudia-pet |
| 右键 →「动作」 | 按分组（日常 / 工作 / 心情 / 互动 / 问候 / 节日）列出全部动作，点一个就演 6 秒，然后回到待机 |
| 托盘图标右键 | 和桌宠右键是同一个菜单 |
| 双击托盘图标 | 被「暂时隐藏」时把她叫出来，位置不变；要回到默认位置用右键菜单 |
| 快捷键 `Ctrl+Alt+P`（可改） | 暂时隐藏 / 再按一次显示。可在设置里换成 `Ctrl+Alt+H` 或关闭；快捷键被别的程序占用时注册会失败，设置页会提示 |

她的位置按「离 Claude 窗口右下角多远」记住：Claude 窗口挪动或改大小，她跟着走；下次打开还在原来的地方。

右键「退出」时她会挥手道别再走。之后在同一次 Claude 运行期间不会再被自动叫出来，关掉重开 Claude、重启电脑或自己打开程序（双击安装目录里的 `claudia-pet.exe`）后恢复。

## 运行方式

右键 →「设置…」→「通用」→「运行方式」，所有几只共用：

- **跟着 Claude**：Claude 打开时由插件或桌面端 MCP 把她叫出来，Claude 关掉后一起退出。以前用过的、已经接入 Claude 的，默认就是这个。
- **独立运行**：双击 `claudia-pet.exe` 就出来，不需要 Claude；Claude 关掉也不走，从菜单退出才走。选了「待在 Claude 窗口里」而 Claude 没开（或收进了托盘）时，她先待在桌面上，Claude 窗口出来再回去。第一次使用、直接双击打开、又还没接入 Claude 时，默认是这个，并且待在桌面上。
- 干活状态、额度和任务通知都来自 Claude Code 插件；独立运行、没接入 Claude 时，她只有闲着时的动作和互动。

## 待在哪和多开

右键 →「多开和位置…」（或「设置…」→「多开」）里一次管理所有的 claudia：

- **待在哪**：每一只可以选「Claude 窗口里」或「桌面上」。待在桌面上的那只始终在最上面（全屏看视频时也会盖在上面，不想看到可以按隐藏快捷键），活动范围是所在显示器的工作区，不会进任务栏；可以拖到另一块显示器上。
- **再来一只**：最多同时 5 只。每一只是独立的：名字、大小、手感、活跃程度互不影响，闲着时各做各的动作；额度和 Claude Code 的工作状态是同一份，Claude 干活时她们一起干活。每多一只大约多占一百多兆内存。
- **改名、送走**：每一只都可以单独改名；新加的可以「送走」（第 1 只送不走）。新加的那几只右键菜单底部还有「送走这一只」和「送走所有新加的」。送走的不会保留名字和位置。

托盘图标、系统通知和隐藏快捷键只归第 1 只管：按快捷键是全部一起藏、一起出来。第 1 只退出时（「跟着 Claude」运行时 Claude 关掉也一样），其余的跟着退出；下次启动会把上次开着的几只一起叫回来。

## 动作一览和触发方式

### 跟着 Claude Code 干活

这些动作需要接入「Claude Code 插件」，并且只在 Claude Code 会话里出现；只在 Claude 桌面端聊天时没有工作状态。

| 动作 | 什么时候出现 |
|---|---|
| 听你说 | 你发出一条消息时，片刻后转为「思考」 |
| 思考 | 两次工具调用之间、等模型回复时 |
| 看书 | Claude 读文件、搜文件、列目录（名字里含 read、grep、glob、list、view、cat 的工具） |
| 写东西 | Claude 写入或修改文件（含 write、edit、patch、replace、create 的工具） |
| 查资料 | Claude 上网（含 web、fetch、browse、search、http 的工具） |
| 派活 | Claude 派子任务（含 agent、task、subagent、delegate 的工具） |
| 敲命令 | 运行命令，以及不属于上面几类的其他工具 |
| 有事问你 | Claude 提问让你选择、请求授权，或 MCP 要你填写内容 |
| 整理记忆 | 压缩上下文（手动 `/compact` 或自动压缩） |
| 开心 | 一轮工作顺利完成 |
| 得意 | 一轮里用了 8 次及以上工具后完成，带胜利特效 |
| 哎呀 | 某个工具出错或被拒绝，或一轮以出错结束 |
| 吃惊 | 你中途打断了这一轮 |
| 道歉 | 出错或被打断后 3 分钟内你又发了消息（多半是在纠正她），她会先说一句「You're absolutely right!」 |
| 忙碌（左 / 右） | 同时有 2 个会话在干活或等你回答：左右来回看，身边每个会话一张小卡片（最多 4 张，多的显示 +N） |
| 忙不过来（左 / 右） | 同时有 3 个及以上会话在干活 |
| 累了 | 额度用掉 90% 以上、她又闲着的时候 |

如果干活的动作持续 3 分钟没有任何新消息（比如 Claude 被中途打断却没发「结束」），她会自己回到待机。「有事问你」不受这个限制，会一直等你。

### 日常

| 动作 | 什么时候出现 |
|---|---|
| 待机 | 平时的样子，有多张图轮换，偶尔眨眼 |
| 哼歌、伸懒腰、抱 Clawd | 闲着时随机出现。间隔按「活跃程度」：安静约 90 秒、标准约 45 秒、活泼约 20 秒，每次上下浮动 20% |
| 打哈欠 | 同上，但要你已经 3 分钟没理她才会出现 |
| 睡觉 | 随机小动作开着（且至少勾了一种动作）时，10 分钟没有任何动静（你没点她、Claude 也没在干活），她会睡着；单击她会打着哈欠醒来 |

随机小动作不会打断干活、拖动、点击或右键点播的动作，可以在设置里整体关闭，或只保留其中几种。

### 问候和节日

| 动作 | 什么时候出现 |
|---|---|
| 时段问候 | 每个时段第一次见到你时演一次：深夜 23–2 点、凌晨 2–5 点、早上 5–11 点、中午 11–14 点、下午 14–18 点、晚上 18–23 点。一直开着时进入新时段，只要她闲着、没睡着，也会打招呼 |
| 节日装扮 | 节日当天第一次见面时演，优先于时段问候：元旦（1 月 1 日）、春节（正月初一到初七）、元宵、端午、中秋、万圣节（10 月 31 日）、圣诞（12 月 24–25 日） |

农历节日的日期内置到 2036 年。正在干活时不打断，只说一句问候。打过的招呼记在本机，重启不会重复。

### 互动和情绪

| 动作 | 什么时候出现 |
|---|---|
| 被摸头 | 左键单击，或右键「摸摸头」 |
| 吃惊 | 右键「戳一下」 |
| 晕乎乎 | 晃她但还没到生气的程度，停下后 |
| 不耐烦 → 鼓脸 → 红温 | 晃得越久红温值越高：到 20 不耐烦，到 45 鼓脸，到 75 红温（冒蒸汽、发抖） |
| 赌气 | 红温约 3.5 秒后背过身去；45 秒没人哄会自己慢慢消气 |
| 被哄 | 生气或赌气时单击摸头 |
| 原谅你了 | 赌气时连摸 3 下；没到赌气时每摸一下红温值降 25，降到 20 以下就原谅你 |
| 再见 | 右键「退出」时 |
| 撞头 | 扔出去撞到 Claude 窗口的顶边，或撞到左右边时（三分之一）偶尔出现，撞上那一刻就换 |
| 摔倒 → 爬起 / 站不稳 → 趴地 → 爬起 | 扔出去落到底边（6 成摔倒、4 成站不稳）或撞到左右边（各三分之一）时偶尔出现，停稳后开始演；坐着或趴着时单击她会扶她起来 |

碰边动作不是每次都有：碰撞够快才算一次碰边，第 1 次约 7% 的机会，之后每次加约 7%，第 7 次起封顶 50%；演过一次、或 1 分钟没碰边就从头算，一次扔出去最多演一次。之前被晃出火气时，她摔的时候说的是生气的话，爬起来再按火气发作；演过就不再晕乎乎。撞头时头顶会转小星星，摔倒、站不稳、趴地着地时会扬起一团灰。Claude 在干活时只闪一下就回去干活，在等你回答时只说一句「好痛」，好几个会话在忙时不会出现。可以在设置「互动」页关掉。

红温值不管它也会每秒降 2（赌气时不降，要哄）。在下面几种情况下，晃她不会马上生气：

- **Claude 正在干活**：她只抱怨一句「别晃啦，我在干活呢」，然后接着干；等这一轮干完，再按积攒的火气发作，换一套「干活时被晃」的台词。
- **在等你回答**：她不会换掉提问的样子，只催你快回答。
- **好几个会话同时在忙**：身边的小卡片会被晃得东倒西歪。

## 设置

右键 →「设置…」打开。

| 页面 | 可以改什么 |
|---|---|
| 外观 | **人物大小**（60%–160%，可还原）；**文字大小**（60%–160%，名牌、气泡、额度的字；锁住时跟着人物大小一起变）；**显示名字**开关；**自定义名字**（最多 20 个字符，保存后立即显示，留空或点「还原」恢复 `claudia`）；**背景光晕**（自动 / 始终显示 / 关闭，自动时深色模式下不显示） |
| 多开 | 每一只的名字、待在 Claude 窗口里还是桌面上、送走；再来一只（最多 5 只） |
| 额度 | 显示样式：文字，或每个额度一条的额度条（剩得越少颜色越暖）；**额度文字光晕**开关（额度文字和额度条里的字外面的一圈白色描边，关掉后只剩纯文字，名牌上的名字不受影响） |
| 接入 Claude | Claude Code 插件、Claude 桌面端（MCP）两项的接入和撤销，并显示插件上次发来消息的时间 |
| 互动 | **点击 Q 弹**开关；**碰边动作**开关（撞头、摔倒、趴地）；**拖拽与抛掷**开关（关闭后直接跟手、不会被扔出去）；**力度**（越大跟得越紧、扔得越快）；**重力**（0 为无重力）；**反弹系数**；**地面摩擦**；**弹性幅度**（人物的挤压变形，0 为关闭）；**顶部反弹**开关；一键恢复默认手感 |
| 日常 | **随机小动作**开关；**活跃程度**（安静 / 标准 / 活泼）。闲着时从哼歌、伸懒腰、打哈欠、抱 Clawd 和发呆小动作、魔法、偷吃零食、Claude 梗、才艺、玩耍、吃喝（按饭点、季节、节气）、时令（按季节，七夕 / 中元 / 重阳前后）、手工、自己走动这些组里随机挑 |
| 通用 | **运行方式**（跟着 Claude / 独立运行，见上文）；**任务通知**：完成或出错、等待授权或回答、仅在 Claude 不在前台时通知，三项默认都打开；**隐藏快捷键**；**省电模式**（身边特效刷新慢一点、闲着时更快停下，人物动作照旧）；打开**角色**文件夹和**数据和日志**文件夹 |
| 关于 | 版本、项目来源、素材授权和商标说明 |

Windows 的勿扰模式和通知设置会影响任务通知能不能弹出来。

## 安装

目标平台为 Windows 10/11，目前只在 Windows 11 上实际验证过。运行需要 .NET Framework 4.8（Windows 自带）和 Microsoft Edge WebView2 运行时（Windows 11 自带）。

**直接下载**：在 [Releases](https://github.com/kirito1207/claudia-pet/releases) 下载 `claudia-pet-版本号-win.zip`，解压到一个以后不会挪动的文件夹（比如 `%LOCALAPPDATA%\Programs\claudia-pet`），双击里面的 `claudia-pet.exe`：第一次打开、还没接入 Claude 时，她以「独立运行」待在桌面上。想让她跟着 Claude 出现、待在 Claude 窗口里，按下面「接入 Claude」接入，再在「设置…」→「通用」把运行方式改成「跟着 Claude」、在「多开」里把待在哪改成「Claude 窗口里」。Claude 的接入配置里记着程序所在的位置，以后挪了文件夹，要重新接入一次。

**自己构建**：构建只需要 PowerShell 7，不用装 .NET SDK 或 Visual Studio。第一次构建会从 nuget.org 下载 WebView2 SDK。在项目根目录执行：

```powershell
pwsh -NoProfile -File scripts/build.ps1
pwsh -NoProfile -File scripts/install.ps1
```

程序装在 `%LOCALAPPDATA%\Programs\claudia-pet`，设置、日志和状态文件在 `%USERPROFILE%\.claudia`，不需要管理员权限，也不会加开机自启。

## 接入 Claude

右键她 →「设置…」→「接入 Claude」，把两项都点「接入」：

1. **Claude Code 插件**：新开一个 Code 会话后生效。负责工作状态、额度和通知，会话开始时也会把她叫出来。
2. **Claude 桌面端（MCP）**：完全退出 Claude 再打开后生效。Claude 一打开就把她叫出来，只聊天、不开 Code 会话时她也在。这个 MCP 不提供任何工具，只用来跟着 Claude 一起启动。

接入前会先备份要改的配置：插件改 `~/.claude/settings.json`，桌面端改 `claude_desktop_config.json`，备份名为 `原文件名.bak-claudia-时间`，只保留最近 3 份。也可以运行安装目录里的 `claudia-pet.exe --connect all` 一次接入两项。

## 卸载

```powershell
pwsh -NoProfile -File scripts/uninstall.ps1
```

卸载会撤销两项接入，删除程序和数据；加 `-KeepData` 可以保留设置和数据。

## 本机数据

Claude Code 插件只往本机的 `%USERPROFILE%\.claudia\state` 写几个小文件：当前动作、用到的工具名、会话编号、额度百分比和通知事件。不写对话内容、代码或文件路径。claudia-pet 不联网，不向任何模型 API 发请求，动作和台词都是预设的。

## 已知限制

- 只认 Claude 桌面端。Linux 版另见 [linux/README.md](linux/README.md)，还不能待在 Claude 窗口里。
- 目前只在 Windows 11、单显示器、100% 缩放下完整用过；多显示器（包括桌面模式下把她拖到另一块屏幕）、其他缩放比例和 Windows 10 还没有完整验证。
- 真实 Code 会话里的 Windows 通知还没有完整验收。

## 来源与授权

claudia-pet 不是从零写的，下面这些部分来自别人的作品，请在转载、改编时一并保留。

| 部分 | 来源 | 授权 |
|---|---|---|
| 程序主体（WPF + WebView2 外壳、网页、特效、Claude Code 插件），以及大部分玩法：工作状态动作、晃她生气和哄好、时段和节日问候、多会话卡片、出错后认错、额度显示 | 改自 [CrossPet](https://github.com/lokicorvus/crosspet) v1.3.8，作者 lokicorvus 及 CrossPet contributors | MIT，原版权声明保留在 [LICENSE](LICENSE) 和 [upstream/CrossPet-LICENSE](upstream/CrossPet-LICENSE) |
| 拖拽、抛掷的物理公式（`web/dsh-physics.js`） | 原样摘录自 [dsh-pet](https://github.com/PC2005-cloud/dsh-pet) 0.3.7 的 `runtime/electron-helper/shared-core.js`，作者 PC2005-cloud | MIT，许可全文在 [NOTICE.md](NOTICE.md) |
| 右键「动作」分组菜单、柔和菜单样式 | 参照 dsh-pet 的交互和样式自行实现（悬停色换成了浅橙） | 本项目代码，MIT |
| 贴在 Claude 窗口里跟随、拖拽适配层、点击 Q 弹、碰边动作、晃动后停稳再反应及其优先级、日常动作的频率和开关、Windows 任务通知策略、桌面端 MCP 启动 | claudia-pet 在 CrossPet 基础上新增或改写 | 本项目代码，MIT |
| 桌面模式（始终置顶并定时重新置顶、按显示器工作区活动）和多开 | 参照 dsh-pet 桌面模式的行为自行实现（dsh-pet 是 Electron 一个进程多个窗口，本项目是每只一个进程） | 本项目代码，MIT |
| 碰边动作立绘（撞头、摇晃、摔倒、趴地、爬起） | 以 CrossPet 的设计参考图和现有立绘为参考，在 OpenAI Codex 中用其内置 image_gen 工具生成，再由 `scripts/prepare-sprites.py` 统一大小和底边对齐 | 作为 CrossPet 素材的衍生作品，沿用 CC BY-NC-SA 4.0；提示词和附图见 [docs/prompts/](docs/prompts/) |
| Claude 娘立绘、角色设定、台词（碰边动作的立绘和台词除外，台词为本项目新写） | 来自 CrossPet，立绘和台词与 CrossPet v1.3.8 原文件一致，只把默认名字从「Claude」改成了「claudia」。按 CrossPet 的说明，立绘由 CrossPet 用 AI 生图工具绘制，形象参考社区流行的 Claude 娘设定（CrossPet 列出的参考有 [ai-school-op](https://github.com/lshhhhhhh/ai-school-op)、[openpet-ai-girls](https://github.com/AwesomeHou/openpet-ai-girls)）；社区设定最初的作者未确认 | CC BY-NC-SA 4.0，见 [characters/LICENSE.md](characters/LICENSE.md)（CrossPet 原文，未改动） |
| 按动画比例重画的立绘（听你说、看书、忙碌、查资料、哎呀、累了、鼓脸、赌气、晕乎乎、被哄、原谅你、六个时段问候、元旦） | 以 CrossPet 的设计参考图、动作包待机帧（比例）和原有同名立绘（姿势）为参考，在 OpenAI Codex 中生成，再由 `scripts/prepare-sprites.py` 统一大小和底边对齐 | 作为上述素材的衍生作品，沿用 CC BY-NC-SA 4.0；提示词和附图见 [docs/prompts/立绘重画-统一比例/](docs/prompts/立绘重画-统一比例/) |
| 动画动作（待机、思考、写东西、敲命令、整理记忆、睡觉、开心、吃惊、被摸头、不耐烦、再见、哼歌、伸懒腰、打哈欠、六个节日，以及被拎起来、闲置小动作、才艺、玩耍、吃喝、时令、偷吃零食、余额钱袋和走路，`characters/claude/anim/`） | 作者 hunmer，来源 [hunmer/aboutme-pets](https://github.com/hunmer/aboutme-pets)（`pets/claude` 动作包）；以 CrossPet 的 Claude 娘为基准 AI 生成并抠像转换，原样使用 | CC BY-NC-SA 4.0，作者在 [hunmer/aboutme-pets#1](https://github.com/hunmer/aboutme-pets/issues/1) 书面授权；见 [NOTICE.md](NOTICE.md) |
| 软件图标（claudia 抱 Clawd） | 以 CrossPet 原图标中的 Claude 娘头像、CrossPet 立绘 `characters/claude/clawd.webp` 为参考，在 OpenAI Codex 中用其内置 image_gen 工具编辑生成，之后只做了格式和尺寸转换 | 作为上述素材的衍生作品，沿用 CC BY-NC-SA 4.0；完整提示词见 [icon/README.md](icon/README.md) |
| Clawd（立绘和图标里的橙色像素螃蟹玩偶） | Anthropic 为 Claude Code 使用的形象 | 相关权利归 Anthropic 所有，本项目只作同人致敬，不对其主张任何权利 |
| macOS 外壳（`mac/`：Swift + AppKit + WKWebView、聊天模式动画、菜单栏图标、隐藏快捷键等） | 本仓库在 claudia-pet 0.4.2 基础上新增，对照 Windows 版 `app/` 和 Linux 版 `linux/` 的行为实现 | 本仓库代码，MIT |
| WebView2 SDK | 构建时从 nuget.org 下载的 `Microsoft.Web.WebView2` 1.0.3537.50，不放在仓库里 | 按微软该包的许可 |

- **CC BY-NC-SA 4.0** 意思是：可以转载和改编，但要署名、**不能商用**，改编后的素材也要用同样的协议发布。
- 「Claude」和 Clawd 相关权利归 Anthropic 所有。claudia-pet 是非官方同人项目，没有获得 Anthropic、CrossPet 或 dsh-pet 作者的官方背书。
- 如果你是相关作品的作者，对这里的使用方式有异议，请提 Issue，我们会尽快修改或移除。

更完整的说明见 [NOTICE.md](NOTICE.md)、[素材说明](characters/README.md) 和 [图标说明](icon/README.md)。开发交接见 [HANDOFF.md](HANDOFF.md)，发布前检查见 [发布审计](docs/PUBLISHING_AUDIT.md)。
