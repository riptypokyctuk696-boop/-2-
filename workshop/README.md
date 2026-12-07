# Steam Workshop publication for ChaosMod v0.3.0

Official Mega Crit uploader: https://github.com/megacrit/sts2-mod-uploader/releases

**Prerequisites:** An installed and successfully tested `ChaosMod.dll` + `ChaosMod.pck` + `ChaosMod.json` in `<game>/mods/ChaosMod/`, matching game public-beta `v0.114.0`. BaseLib (Steam item `3737335127`) must be enabled when testing. Close STS2 before staging/uploading, but keep Steam open and logged in.

## Quick way on Windows

1. Clone or download this repository.
2. If you have not installed the compiled mod yet, run `build-and-install.ps1 -GameDir "<Steam STS2 folder>"` in PowerShell. This step requires the .NET 9 SDK.
3. Double-click `workshop-publish.bat` in the repository root. It auto-detects Steam libraries when possible, stages the 3 game-ready files, downloads the official **v0.2.0 Windows x64 uploader** when missing, checks the official release SHA-256, and uploads using your running Steam client.
4. Alternatively, stage without uploading:

   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\package-workshop.ps1 -GameDir "D:\SteamLibrary\steamapps\common\Slay the Spire 2"
   ```

   Then publish on purpose with the same command plus `-Upload`.

5. The new item is **private** by default. When Steam reports success, check `workshop/ChaosMod/mod_id.txt` and the published item URL. If prompted, accept the Steam Workshop legal agreement.
6. On a clean test installation, disable/remove the manually installed local `mods/ChaosMod` copy, then subscribe to the private workshop item and verify it loads in STS2. Confirm the Fool starting deck, relic, rewards and cards, and test with BaseLib subscribed/enabled.
7. After confirming, change `visibility` from `private` to `public` in `workshop/ChaosMod/workshop.json`, then run the publish script again to update **the same item**.

## Files and safety

- `workshop/ChaosMod/workshop.json`: title, description, privacy and BaseLib Steam dependency. Edit as needed.
- `workshop/ChaosMod/image.png`: workshop cover, must be **less than 1 MB**.
- `workshop/ChaosMod/content/`: contains **only** compiled `ChaosMod.dll`, `.pck`, `.json`; never upload game DLLs or source cache.
- `workshop/ChaosMod/mod_id.txt`: created by the official uploader. **Do not delete it or commit it to GitHub.** Without it, a later upload can create a second workshop item instead of updating the existing one.
- `tools/`: downloaded official uploader (ignored by Git), **not** uploaded to Steam.
- `SpireAdvisor` is optional. This mod is not affiliated with the SpireAdvisor author and does not package AI weights.

The uploader is connected to the **Steam account currently signed into Steam**. This repository/ChatGPT session does not upload to Steam itself; the upload happens only when you run the tool on your own Windows computer. The game version and Harmony hooks can become incompatible after patches, so re-test before changing public release compatibility claims.