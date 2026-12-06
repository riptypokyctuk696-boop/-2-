# 将更新推送至现有 GitHub 仓库

当前官方维护仓库：[riptypokyctuk696-boop/-2-](https://github.com/riptypokyctuk696-boop/-2-)

项目已有仓库，**不需要重新建仓**。仓库根目录就是 `ChaosMod.csproj` 所在位置。构建安装指南请见 [INSTALL_zh-CN.md](INSTALL_zh-CN.md)。

## 下载源码

在仓库主页点击 **Code → Download ZIP**，或使用 Git：

```powershell
git clone https://github.com/riptypokyctuk696-boop/-2-.git
cd -2-
```

随后按 README 所示编译安装。

## 提交后续更新

建议使用 GitHub Fork + Pull Request 以便审核。仓库所有者也可以直接维护：

```powershell
git clone https://github.com/riptypokyctuk696-boop/-2-.git
cd -2-
# 在这里修改代码、资源、文档，并先完成源码校验和实机测试
python scripts/check_source.py
git add .
git commit -m "Update ChaosMod"
git push origin main
```

若更愿意从本地完整的源码包开始，`publish-to-github.ps1` 会把源码复制到临时克隆的**现有仓库**，生成增量提交并推送。该脚本不会新建远程仓库，也不会强制推送。它需要 Git for Windows 和可用的 GitHub 凭证。

## 发布原则

不要提交游戏本体、`sts2.dll`、BaseLib 二进制、SpireAdvisor 模型权重、私人存档、日志或访问令牌。本仓库当前为源码版本，`v0.3.0` 仍需 Windows 游戏内的编译和实战验证。没有明确许可之前，勿默认代码允许再发行。
