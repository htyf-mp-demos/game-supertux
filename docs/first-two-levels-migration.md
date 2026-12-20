# SuperTux 前两关迁移基线

源项目固定在 commit `7221469f7ec2f74014fb46131405743d4389f4b9`。运行时只读取 HTYF 工程内的资源，不依赖源仓库路径。

## 关卡范围

| 顺序 | 源文件 | 原始尺寸 | 世界尺寸 | 主要对象 |
|---|---|---:|---:|---|
| 1 | `data/levels/world1/welcome_antarctica.stl` | 310 × 30 格 | 9920 × 960 px | 7 Snowball、3 Smartball、1 Jumpy、1 Mr. Bomb、1 Mr. Iceblock、1 Stalactite、24 Weak Block、1 Firefly、1 Secret Area |
| 2 | `data/levels/world1/journey_begins.stl` | 380 × 35 格 | 12160 × 1120 px | 6 Snowball、5 Smartball、1 Jumpy、2 Mr. Bomb、1 Mr. Iceblock、1 Smartblock、1 Spiky、1 Sleeping Spiky、2 Stalactite、3 Bonus Block、4 Coin、1 Firefly、1 Secret Area |

`tools/import_supertux_levels.py` 将原始 S-expression 数据确定性转换为：

- `assets/levels/welcome_antarctica.json`
- `assets/levels/journey_begins.json`

转换结果保留全部 tile ID、图层尺寸、solid 标志、对象类型、坐标和对象属性。当前运行时已按原尺寸装载两关，并从 solid 图层生成合并碰撞矩形。

## 生命周期

当前流程已经连通：

1. 标题页进入冰雪岛地图。
2. 第一关默认开放，第二关锁定。
3. 进入关卡后初始化生命、计时、金币、秘密区和检查点。
4. 暂停、宿主失焦自动暂停、继续、重开、返回地图均释放触控状态。
5. 掉落后扣除生命并从最近 Firefly 检查点重生。
6. `endsequence` 源触发器完成关卡；第一关结算后解锁第二关并显示“下一关”。
7. 完成状态、累计金币、最佳金币、最佳时间、音乐、音效和触觉设置写入本地存档。
8. 第二关完成后可重玩或返回地图，形成完整的标题→地图→关卡→结算→下一关/重玩生命周期。

## 虚拟摇杆评估

已验证 Godot 4.7.2 原生 `VirtualJoystick`，它包含 Fixed、Dynamic、Following、死区、限幅、多方向 InputMap 和触摸信号。本项目采用 Following 模式，并保留自定义皮肤、10% 死区、70% 跟随阈值和横向专用动作。

评估过的第三方候选：

| 方案 | 许可证 | 能力 | 结论 |
|---|---|---|---|
| [MarcoFazioRandom/Virtual-Joystick-Godot](https://github.com/MarcoFazioRandom/Virtual-Joystick-Godot) | MIT | Fixed / Dynamic / Following、死区、InputMap | 功能成熟，但会重复 Godot 4.7.2 原生能力 |
| [Repechul/Virtual-Joystick-DX](https://github.com/Repechul/Virtual-Joystick-DX) | MIT | Godot 4.6+、4.7 测试、三种模式、输入映射 | 兼容性较新，仍会增加外部维护面 |
| [abdulroufsidhu/godot_touch_screen_joystick](https://github.com/abdulroufsidhu/godot_touch_screen_joystick) | MIT | Godot 4、多点触控、动态落点 | 实现小，但 Following 与原生方案相比没有优势 |

采用原生类后不下载或复制第三方代码，因此没有新增第三方依赖或许可证文件。

## 完整迁移状态

| 范围 | 状态 | 说明 |
|---|---|---|
| 两关尺寸、tile ID、solid 图层、对象坐标 | 已迁移 | 转换器与 JSON 已落盘 |
| 两关选择、锁定、解锁、结算、下一关 | 已迁移 | 存档向后兼容旧 `welcome_complete` |
| Tux 小/大/火焰/冰冻状态 | 已迁移 | 受伤降级、碎砖、弹射物与冻结链路可用 |
| Snowball、Smartball、Jumpy | 已迁移 | 包括踩踏、悬崖掉头与冻结/踢冰块 |
| Mr. Bomb、Mr. Iceblock、Smartblock | 进行中 | 位置已按源关卡生成，当前临时复用基础移动敌人行为 |
| Spiky、Sleeping Spiky、Stalactite | 已迁移基础行为 | 尖刺怪接触伤害、睡眠唤醒和冰锥感应坠落已接入源素材；动画细节继续对齐 |
| 源 tile 图像与斜坡碰撞 | 进行中 | 当前按原 tile 占用生成矩形碰撞和雪地渲染；需继续生成源图块 atlas 与斜坡多边形 |
| Decal、信息块文本、终点演出 | 进行中 | 坐标与触发器已保留，专属美术和序列演出待接入 |

“完整”验收要求是两关所有对象不再使用临时行为、源图块和贴花可见、斜坡/单向平台/冰面物理与源关一致，并在 iOS、Android HTYF 包内完成从标题到第二关结算的真机回归。
