# SuperTux HTYF Godot Migration / SuperTux 红糖云服 Godot 迁移版

将 SuperTux 逐步重实现为 Godot 4.7 横版小游戏；当前版本已导入原版前两关的完整尺寸、solid 地形数据和对象坐标，连通选关、锁定、解锁、结算与下一关流程，并使用 Godot 4.7 原生 Following 虚拟摇杆、加大触控按钮、Jumpy、秘密区、Spiky、睡眠 Spiky、坠落冰锥、火焰与冰冻能力、检查点和持久化设置。

SuperTux is being incrementally reimplemented as a Godot 4.7 platform game. The current build imports the original dimensions, solid terrain data, and object coordinates of the first two levels. Level selection, locking, unlocking, results, and next-level flow are connected. Controls use Godot 4.7's native Following joystick and larger action targets.

![v0.8.2 gameplay with Jumpy and the secret area](docs/assets/jumpy-secret-v0.8.2.png)

## 预览、分享与使用 / Preview, Share and Use

### 预览 / Preview

当前可在 Godot 4.7.2 本地预览：

```bash
/Applications/Godot.app/Contents/MacOS/Godot --path ~/code/htyf-miniapps/games/supertux
```

体验路径：`开始游戏 / Start Game` → `冰雪岛 / Icy Island` → `欢迎来到南极洲 / Welcome to Antarctica`。完成第一关后会解锁 `旅程开始 / The Journey Begins`，结算页也可直接进入下一关。进入关卡后，在左下区域任意位置按住并拖动即可移动；原生 Following 摇杆会在长距离拖动时跟随拇指，右侧跳跃与行动按钮使用更大的隐藏触摸区、滑入识别和按压反馈。

Local preview is available with Godot 4.7.2 using the command above. Hold and drag anywhere in the lower-left control zone to move; the stick follows the initial thumb position, preserves analog strength, and releases cleanly while the other thumb uses jump or action. The final section now includes a constantly bouncing Jumpy and a high secret area, with discoveries shown in the HUD and results. The title screen includes bilingual help and persistent music, sound, and haptic settings. Big Tux breaks bricks into four moving fragments. Fireballs and iceballs bounce along the ground; iceballs reverse at walls. Ice freezes enemies for eight seconds; touching a frozen enemy kicks it, while fire thaws it early.

### 分享 / Sharing

远程分享当前不可用。`app.json` 的 `appUrlConfig` 和 `zipUrl` 尚未配置真实 HTTPS 地址，当前模板地址不能作为可用预览。完成部署后，将从最终公开配置生成分享链接及 `docs/assets/htyf-share-qr.png`。

Remote sharing is currently unavailable because `appUrlConfig` and `zipUrl` do not yet point to deployed HTTPS resources. After deployment, the final public configuration will be used to generate the share link and `docs/assets/htyf-share-qr.png`.

### 在红糖云服 App 中添加 / Add in the HTYF App

发布后：

1. 访问[红糖云服官网](https://mp.dagouzhi.com)，通过下载入口安装并打开红糖云服 App。
2. 打开 App 的扫码/添加入口并允许相机权限。
3. 扫描本 README 后续发布的分享二维码，等待项目添加和加载。
4. 按上述体验路径验证核心功能。可把分享链接或二维码图片发送给其他用户重复这些步骤。

After publishing:

1. Visit the [HTYF website](https://mp.dagouzhi.com), use its download entry, and open the HTYF App.
2. Open the scan/add entry and grant camera permission when requested.
3. Scan the share QR that will be published in this README, then wait for the project to be added and loaded.
4. Follow the preview path above. Share the link or QR image so another user can repeat these steps.

## 开发 / Development

- 引擎 / Engine: Godot 4.7.2
- 主场景 / Main scene: `scenes/main/main.tscn`
- HTYF SDK autoload: `_HTYF_SDK/htyf_sdk.tscn`
- 自动测试 / Automated tests:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path ~/code/htyf-miniapps/games/supertux --script res://scripts/tests/run_tests.gd
```

迁移范围和缺口记录在 `.htyf-migration/checklist.md`、`docs/htyf-migration-gaps.md` 与 `docs/first-two-levels-migration.md`。

Migration scope and gaps are tracked in `.htyf-migration/checklist.md` and `docs/htyf-migration-gaps.md`.
