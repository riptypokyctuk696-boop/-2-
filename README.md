# 混沌 · 愚者替换版（ChaosMod）

**《杀戮尖塔 2》玩家自制 Mod · v0.3.0 · 适配游戏 public-beta v0.114.0 / BaseLib 3.4.9**

> 把原版**愚者（FOOL）**替换成五职业混合玩法的「混沌」，用原版愚者的角色身份供 SpireAdvisor 的 `FOOL` 模型实验。游戏中的名称和角色模型仍然是愚者。**不新增角色，不修改游戏原版 DLL。**

本仓库保存 **C# 源码、Godot 资源、双语卡牌文本和 Windows 构建脚本**；不包含预编译 DLL/PCK、游戏本体、BaseLib DLL 或第三方 AI 模型。需要在装有游戏的 Windows 电脑上编译并验证。

## 游戏内容

| 项目 | 设定 |
| --- | --- |
| 实际角色 ID / 外形 | `FOOL` / 保留愚者原版模型、名字和动画 |
| 初始生命 / 每回合能量 | **73** / **3** |
| 初始牌（12 张） | 五职业各 1 张打击、1 张防御（10张）＋「混合打」「混合防」 |
| 初始遗物 | **混沌核心**（替换愚者原初始遗物） |
| 普通战斗卡牌奖励 | **铁甲战士、静默猎手、故障机器人、亡灵契约师、储君**五职业的普通/罕见/稀有卡，**不包含自然掉落的无色牌和愚者牌** |
| 无色牌 | **商店、遗物和其他特殊来源仍可取得**；没有修改原生 `ColorlessCardPool`。部分遗物仍可能让无色牌进入奖励 |
| 原有愚者箭矢槽 | 保留 1 个，作为原版身份的兼容结构 |

### 混沌核心（初始遗物）

- **战斗胜利后恢复 2 点生命值**。
- **每场战斗开始时召唤 5 点奥斯提**；后续回合**不自动召唤**。
- **战斗首回合额外抽 1 张牌**。
- **进入战斗获得 2 颗辉星**。
- **每场战斗增加 2 个空充能球位，并生成 1 个闪电球**。

### 专属初始牌

**混合打 / Mixed Attack**：攻击，2费。造成 **8** 点伤害，给予 1 层虚弱和 1 层易伤；若奥斯提存在且存活，则由奥斯提再造成等于**其当前生命值**的伤害；激发**最右侧**充能球。升级后：伤害 **10**、虚弱与易伤均为 **2** 层，其他效果不变。

**混合防 / Mixed Defense**：技能，2费。获得 **10** 点格挡，选择弃掉 1 张手牌；**召唤 3**，生成 **1 个闪电球**。升级后：格挡 **12**，召唤 **5**，其他效果不变。

> 额外说明：奥斯提的伤害读取出牌时的**当前 HP**，不是最大 HP，也不是玩家自身 HP。混合打先造成基础伤害及施加减益，再进行奥斯提攻击。游戏的 `OrbEvokeType` 没有“末尾”枚举，代码直接调用 `OrbCmd.EvokeLast`。

## 安装（源码编译）

详见 **[Windows 安装教程](docs/INSTALL_zh-CN.md)**。最简步骤：

1. 在 Windows 安装《杀戮尖塔2》**含愚者的 public-beta v0.114.0**，确认已安装 **BaseLib 3.4.9** 和 **.NET 9 SDK**，关闭游戏。
2. 下载仓库 ZIP / 克隆仓库，打开 PowerShell，进入包含 `ChaosMod.csproj` 和 `build-and-install.ps1` 的目录。
3. 运行下列命令（根据实际安装路径修改）：

```powershell
powershell -ExecutionPolicy Bypass -File .\build-and-install.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Slay the Spire 2"
```

4. 脚本成功后，确认游戏目录存在 `mods\ChaosMod\ChaosMod.dll`、`ChaosMod.pck`、`ChaosMod.json`。
5. 重新启动游戏，**选择原版愚者**，检查初始 HP、卡组和遗物。若安装 SpireAdvisor，请手动选择 **FOOL** 模型并验证 F10 自动执行。

此脚本使用 .NET 和 PckPacker 打包，无须手工打开 Godot。每次更新会先将旧 `ChaosMod` 的三个安装文件备份到游戏目录的 `ChaosMod-backups`，不会修改 `HuaxueMod` 或游戏本体。

### 卸载 / 回退

退出游戏后，把游戏目录中的 `mods\ChaosMod` 整个移走或删除即可禁用。回退旧版时，把 `ChaosMod-backups` 里对应备份文件**三个一起**复制回 `mods\ChaosMod`，不要混用新旧 DLL、PCK 和 JSON。替换前建议备份存档，旧版「混沌」独立第六职业存档可能无法在本版继续。

## 与 AI 兼容

本 Mod **保留游戏内原生 `FOOL` 角色对象和 ID**，因此可以避免 SpireAdvisor 对自定义角色 ID 的严格模型匹配检查。但五职业牌、奥斯提、辉星和充能球的组合仍偏离 FOOL 模型的训练分布；新卡或陌生 ID 也可能被编码为 `<UNK>`。**能显示行动概率 ≠ 已验证能自动出牌**，需要实机确认 F10 行为。

## 调整记录

见 [CHANGELOG.md](CHANGELOG.md)：v0.3.0 根据多次实机测试，调整混沌核心、混合卡以及无色牌掉落规则。

## GitHub 建仓和发布

本仓库目录已整理为可直接提交的 Git 项目。连接 GitHub CLI 后，可在项目根目录运行：

```powershell
# 初次使用先安装 Git for Windows 和 GitHub CLI，再登录：
gh auth login
# 默认创建私人仓库，避免意外公开；确认后可改成 -Visibility public：
powershell -ExecutionPolicy Bypass -File .\publish-to-github.ps1 -Visibility private
```

脚本将创建 `sts2-chaos-fool-override` 仓库并推送源码。**不会发布游戏本体、游戏 DLL、构建缓存或个人日志**。如果想手动建仓，见 [GitHub 发布说明](docs/PUBLISH_GITHUB_zh-CN.md)。

## Steam 创意工坊发布

本仓库已包含 [工坊发布教程](docs/WORKSHOP_RELEASE_zh-CN.md)、`workshop/ChaosMod/workshop.json` 以及 `workshop-publish.bat`。
发布者在 Windows 上**先完成游戏实机测试并编译安装**，再双击 `workshop-publish.bat`，即可从已安装的 `mods\ChaosMod` 生成工坊载荷并通过 Mega Crit 官方工具发布（默认私人可见）。Steam 工坊依赖 BaseLib，上传 `content/` 只包含 `ChaosMod.dll`、`ChaosMod.pck`、`ChaosMod.json`，不会上传源码或游戏本体。

## 项目结构

```text
Code/Cards/                  混合打 / 混合防
Code/Relics/                 混沌核心
Code/Patches/                原生 FOOL 血量、初始牌、卡池补丁
ChaosMod/images/             图像资源
ChaosMod/localization/       简体中文、英文文本
ChaosMod.csproj              C# 项目配置
ChaosMod.json                Mod 清单
build-and-install.ps1        Windows 编译安装
publish-to-github.ps1        同步至现有 GitHub 仓库
workshop-publish.bat         工坊上传入口（私人测试）
scripts/package-workshop.ps1 打包及调用官方上传器
scripts/check_source.py      无游戏依赖的源码规格检查
```

## 开发与适配说明

- 基于游戏 `v0.114.0`、BaseLib `3.4.9` 的接口构建；游戏更新可能导致需要修改补丁。
- 其他修改 `Fool.StartingDeck`、`Fool.StartingRelics` 或 `FoolCardPool.GenerateAllCards` 的 Mod 可能发生 Harmony 补丁冲突。
- **本次发布的是源码构建包，不是已通过实机验证的预编译安装包**。静态检查可通过，但编译与运行需在你的 Windows 游戏环境中完成。
- 未指定开源许可证；如需允许他人修改、再发行，请仓库所有者另行选择许可证。