# 「混沌·愚者替换版」发布至 Steam 创意工坊

当前版本：**v0.3.0**。目前只针对《杀戮尖塔2》**public-beta v0.114.0** 与 **BaseLib 3.4.9** 开发；游戏更新后应重新编译并实测。

## 首次发布（Windows）

1. 确认本机游戏目录中的 `mods\ChaosMod\` 已经有成功运行过的 `ChaosMod.dll`、`ChaosMod.pck`、`ChaosMod.json`。这个工坊上传包需要**编译结果**，GitHub 源码本身不够。如未编译，先运行仓库根目录的 `build-and-install.ps1`。
2. 打开 Steam，登录你希望发布作品的 Steam 账号；先退出游戏本体。
3. 下载整个 GitHub 仓库，解压后直接双击根目录的 **`workshop-publish.bat`**。它会寻找游戏目录，打包已安装的三个 Mod 文件，在需要时从官方 GitHub 下载经 SHA-256 校验的上传器，并调用官方 `ModUploader.exe` 发布。
4. 如果自动定位失败，打开 PowerShell 手动指定实际游戏安装目录：

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\package-workshop.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Slay the Spire 2" -Upload
   ```

5. 默认发布为 **`private`（仅自己可见）**。Steam 可能提示接受创意工坊法律协议。成功后在 `workshop\ChaosMod\` 下保留 `mod_id.txt`；以后更新用它识别同一工坊物品。
6. 先在测试环境**移走手动安装的 `mods\ChaosMod`**，通过 Steam 创意工坊订阅自己的作品，再测试是否能正常下载、启用、读取 BaseLib，以及是否正确替换原版愚者。别让本地安装遮住工坊版的错误。
7. 测试通过后，把 `workshop\ChaosMod\workshop.json` 的 `visibility` 改成 `public`，重新执行 `workshop-publish.bat`，即可公开同一个工坊条目。

## 已准备的内容

- 工坊标题与**中文/英文介绍**，以及真实的玩法说明。
- Steam BaseLib 依赖：`3737335127`。
- 预览图 `image.png`（低于 1 MB）。
- 只发布已编译的三个 Mod 文件，不包含游戏本体、系统 DLL、存档、SpireAdvisor 或 AI 权重。

## 注意

- **此 Mod 使用原版 `FOOL` 身份，属于愚者玩法替换，不会新增第六个角色。** 改了愚者原始 HP、初始牌组、遗物与自然卡牌奖励池。
- 商店和特殊来源仍可获得无色牌；普通自然奖励仅包含五个职业的职业牌。
- 它是会改变游戏平衡的 Mod。若联机，其他玩家也需要相容的 Mod 配置。
- SpireAdvisor 的愚者模型只是一种可选玩法实验；**不承诺 AI 能够正确处理两张新卡和全部五职业互动**。
- 游戏更新、BaseLib 更新，以及其他修改 `Fool.StartingDeck`/`StartingRelics`/`FoolCardPool` 的 Mod 均可能产生兼容问题。
- 先以私人可见测试，不要把源码 ZIP、旧版本 DLL 或其他 Mod 的文件夹直接上传。

[官方上传器及说明](https://github.com/megacrit/sts2-mod-uploader) · [BaseLib 工坊页](https://steamcommunity.com/sharedfiles/filedetails/?id=3737335127) · [本 Mod 源码仓库](https://github.com/riptypokyctuk696-boop/-2-)