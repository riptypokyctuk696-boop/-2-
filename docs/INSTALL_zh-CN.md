# 安装教程（Windows / 从源码构建）

本 Mod 是**修改原版愚者**的游戏性补丁，适用于已经安装原生 Fool 的《杀戮尖塔 2》public-beta `v0.114.0`。不要寻找单独的第六角色。

## 一、准备环境

| 依赖 | 用途 | 检查方法 |
| --- | --- | --- |
| 《杀戮尖塔 2》public-beta v0.114.0 | 提供原生 `Fool` 类型及游戏 DLL | 游戏版本/分支、角色选择存在愚者 |
| BaseLib 3.4.9 | 自定义卡牌和遗物的加载、资源本地化 | `mods/BaseLib` 下应有安装文件 |
| .NET 9 SDK | 编译 `ChaosMod.dll` | PowerShell 运行 `dotnet --list-sdks`，应有 `9.x` |
| PowerShell | 运行脚本 | Windows 自带 Windows PowerShell 5.1 即可 |

游戏参考路径：

```text
D:\SteamLibrary\steamapps\common\Slay the Spire 2
```

在该目录下应能找到：

```text
data_sts2_windows_x86_64\sts2.dll
mods\BaseLib\...
```

**安装前退出游戏**，必要时备份存档。关闭可能占用 Mod DLL 的后台程序。

## 二、下载和解压

在 GitHub 仓库的 `Code` 菜单选择 `Download ZIP`，或使用 `git clone`。解压后找到同时包含以下文件的目录：

```text
ChaosMod.csproj
build-and-install.ps1
ChaosMod.json
Code\
ChaosMod\
```

请在**此目录**打开 PowerShell，而不是在 `ChaosMod\images` 资源文件夹内执行。

## 三、构建并安装

```powershell
powershell -ExecutionPolicy Bypass -File .\build-and-install.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Slay the Spire 2"
```

如果游戏位于 Steam 默认安装路径，将 `-GameDir` 改为实际路径。脚本执行：

1. 校验游戏 DLL 和 .NET 9 SDK。
2. 使用 `dotnet build -c Release` + PckPacker 构建 DLL/PCK；不会手工修改 `sts2.dll`。
3. 校验 DLL/PCK/JSON及 PCK 关键资源。
4. 备份原 `mods\ChaosMod` 下的 DLL、PCK、JSON 到 `ChaosMod-backups`。
5. 复制新版本到：

```text
<游戏目录>\mods\ChaosMod\ChaosMod.dll
<游戏目录>\mods\ChaosMod\ChaosMod.pck
<游戏目录>\mods\ChaosMod\ChaosMod.json
```

只有在看到脚本的 `SUCCESS: installed to ...` 后，才说明构建及文件复制完成；**仍须进游戏验证实际机制**。

## 四、实机确认

重启游戏后，进入原版**愚者**的新局：

- 初始 HP 为 **73**，能量为 **3**，初始牌为 **12** 张。
- 初始遗物是 **混沌核心**，而不是原版的 SongBow。
- 战斗开始：召唤 5、额外抽1、获得 2 辉星、2 个空球位和1个雷球；**第二回合不应额外自动召唤**。
- 战斗胜利回血 **2** 点（不超过最大生命）。
- 混合打普通 **8** 伤害、升级 **10**；奥斯提再打出其当前生命值对应的伤害；激发最右侧球。
- 混合防生成的是**闪电球**；不再生成冰霜球。
- 普通奖励应抽到五职业的职业牌；**没有引入额外无色牌自然掉落**。带有能让无色牌加入奖励的遗物时仍可能出现无色牌，这是预期效果。商店无色牌货架及提供无色牌的遗物/特殊效果应仍可使用。

**AI 测试**：SpireAdvisor 选 `FOOL` 模型后按 F10，观察其是否真正出牌、走图和选卡。能显示动作概率仅代表推理运行，不能替代自动执行验证。

## 五、常见问题

**找不到 `sts2.dll`**：检查游戏所在 Steam 库位置，确认 `-GameDir` 指向游戏根目录而不是 `mods` 或 `data_sts2_windows_x86_64`。

**报错 `.NET 9 SDK unavailable`**：安装 **.NET 9 SDK**（不仅是 Runtime），重新打开 PowerShell 并检查 `dotnet --list-sdks`。

**角色选人界面无“混沌”**：正常；本版直接替换**愚者**，名字和外观不变。

**BaseLib 加载失败**：先单独确认 BaseLib 能运行，再启动 ChaosMod；检查模组版本和依赖。

**自动爬塔仍然不执行**：检查 SpireAdvisor 模型选择是否为 `FOOL`、F10 是否启用、游戏日志是否出现 action blocker / mod mismatch。其 AI 对陌生卡牌可能并不了解。

**其他 Mod 改写愚者卡池**：暂时禁用它们重新测试；多个 Harmony Prefix 对同一方法补丁可能受加载顺序影响。

## 六、更新、卸载与回退

- **更新**：关闭游戏，下载新源码，再运行 `build-and-install.ps1`。脚本自动备份旧文件。
- **卸载**：关闭游戏，删除或移走 `mods\ChaosMod` 整个文件夹。
- **回退**：关闭游戏，从 `ChaosMod-backups` 中选取一个旧版本备份，把 **DLL/PCK/JSON 三个文件一起**放回 `mods\ChaosMod`；避免不同版本混装。
- **存档**：原 v0.1.0 独立角色版本的进行中存档不一定能在替换愚者的版本里继续；换版本前自行备份。

开发反馈请附游戏分支、构建输出、Mod 列表和 `godot.log` 相关报错段落；不要公开含有个人路径或登录信息的完整日志。
