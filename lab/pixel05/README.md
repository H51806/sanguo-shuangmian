# Pixel05 SpriteLab（P4-04 动画管线实验）

> 仅用于验证 Godot 的 `AnimatedSprite2D` / `SpriteFrames`、状态切换、脚底锚点和像素对齐。
> **不是第 1 章美术风格基线，也不是正式关卡工程。**

## 资产

只使用三张“结关”表：

| 动画 | 文件 | 图集 | 帧数/单帧 | 帧时长 | 循环 |
|---|---|---|---|---|---|
| idle | `assets/pixel05/p4_01_idle_96x64.png` | 96×64 | 2 帧，48×64 | 500ms | 是 |
| walk | `assets/pixel05/p4_02_walk_288x64.png` | 288×64 | 6 帧，48×64 | 100ms | 是 |
| attack | `assets/pixel05/p4_03_attack_192x64.png` | 192×64 | 4 帧，48×64 | 80ms（12.5 FPS） | 否，播完回 idle/walk |

锚点：`(24,62)`。`AnimatedSprite2D` 使用 `centered=true`、`offset=(0,-30)`，让脚底落在 `Player` 原点。

## 打开方式

1. Godot 4.4.x → Import → 选择本目录的 `project.godot`。
2. 打开 `scenes/sprite_lab.tscn`，按 F6/F5 运行。
3. 本目录是独立实验工程，不要并入正式 `03-代码/关卡接口` 工程，除非总控确认。

## 操作

- `A/D` 或 `←/→`：移动；松开回 idle。
- `J` 或鼠标左键：播放 attack；播完回 idle/walk。
- `Space`：切换 1x / 2x / 4x 缩放（脚底锚点不变）。
- 顶部 Debug Label 显示：当前状态、动画、帧号、帧时长、缩放、FPS。

## 实验规则

- attack 期间锁定移动，播完再根据按键状态回 idle/walk；这是实验最简规则，不是正式战斗规则。
- attack 每帧按 80ms（12.5 FPS）；出手帧/收招帧/取消窗口待策划和代码确认。
- DebugHUD 的帧时长按 `get_frame_duration() / get_animation_speed()` 显示；Godot 的 `get_frame_duration()` 返回原始时长，不除速度会显示错。
- 纹理过滤 Nearest，项目设置开启 2D 像素对齐；缩放只用整数倍。
- 资产在运行时切成 `AtlasTexture` 并组装为 `SpriteFrames`；如果后续要复用，可在 Godot 里另存为 `resources/hero_sprite_frames.tres`。

## P4-04 验收

- [ ] idle、walk、attack 三者切换正确，idle/walk 循环。
- [ ] 脚底始终贴地线 y=420，锚点无跳动。
- [ ] attack 不循环，播完回 idle/walk。
- [ ] 4x 下无亚像素抖动。
- [ ] 不改任何正式玩法场景。

## 跨线程边界

- **03 代码/关卡接口**：只确认场景模板归属、Godot 版本/路径、动画状态机规范；本实验不改正式工程。
- **02 策划/总控**：像素风是否进入第 1 章风格候选，还是仅限实验占位；当前按“仅实验占位”处理。
- **08 美术**：本场景只验证动画管线，不替代第 1 章风格 brief 和角色三视图。
