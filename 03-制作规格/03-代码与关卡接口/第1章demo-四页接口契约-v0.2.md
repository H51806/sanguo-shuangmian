# 第 1 章 demo 四页接口契约 v0.2

> 线程：03-代码/关卡接口  
> 日期：2026-12-15  
> 依据：`01-总控/默认口径-v0.2.md`（已生效，替代 v0.1；取消硬日历截止，不按日期压缩质量）；本文件替代四页契约 v0.1，v0.1 保留不删。  
> 范围：第 1 章 demo（1-1、1-2、1-3、张角 P1/P2）纸面契约；不写游戏代码、不搭正式关卡、不改源文件。  
> 共同前提：代码与关卡继续待定；D31 已定引擎方向为 Godot `AudioServer`/`AudioStreamPlayer`（不引入 Unity AudioMixer/Wwise/FMOD），但 Godot 版本/可执行文件路径、autoload 实现、文件原子替换、Area2D 能力均标“**未验证**”，待 partner 确认；尚无首个可玩快照。本文件只给接口、参数、验收与问题，不视为实现已确认。

---

## 第 1 页 BossAction / BossPhaseSwitch 事件契约

### 1.1 适用范围与冻结口径

- 适用：1-Boss 张角 P1/P2；P3 不实现（D01/D19）。
- P1：600→420（100–70%）；符剑三连每段 1 心；收刀硬直 1.2s；首次收刀后召唤散兵×2；无强制能力（D17）。
- P2：420→0（D01/D19 取消 P3）；三雷 0.9s 预警、1 心/道；冲击波 1 心、0.35 屏高、700px/s、0.8s 预警；雷甲 90% 全程生效；力竭 2.0s；踩头 60；6±1 窗口；TTK 60–80s（D18）；冲击波施放期间 Boss 无敌；`×3 破防`=踩头 20→60（D04/D20）；不做独立破防条（D20）。
- D32：HP≤420 且当前招式结束后，Boss 音乐做 0.25s 交叉淡化/stinger；**不打断当前招式**。
- 收尾：HP 归零 → 1 键补刀 → demo 结束（D19）；demo 无配音，张角台词只做文字/字幕（D33）。
- 验收关联：不用能力时 P2 血量 420→≥378（≤10% P2 血量），用伤害日志判定（D05）。

### 1.2 唯一“当前招式结束”定义

Boss 动作采用 `BossAction` 状态机：`IDLE → WINDUP → ACTIVE → RECOVERY → IDLE`。  
**“当前招式结束”唯一判定**：当且仅当当前 `BossAction` 满足以下全部条件时，发出一次 `boss_action_finished(action_id)`：

1. 当前 action 已进入 `RECOVERY` 且 recovery 计时走完；
2. 该 action 不会再由任何分段/延迟触发器生成新 hitbox 或新 projectile；
3. 没有已排队的下一段或下一招（`queued_next_action = none`）；
4. 状态切回 `IDLE`。

补充语义：

- **既有残留弹道不阻塞 action 结束（默认建议，待 02/05 确认）**：本招已经生成的符剑/雷等 projectile 可以仍在场；它们单独计数 `residual_projectiles`，不延后 `boss_action_finished`，也不延后 `boss_phase_committed` / 0.25s 切歌。若 05/02 要求等残留弹道清空再切音频，必须另行冻结，不改本定义。
- **多段招式按完整一招计**：符剑三连（3 段）为 1 个 action；三雷（3 道）为 1 个 action；召唤散兵×2 为 1 个 action；冲击波为 1 个 action。不得把符剑三连的每一段或三雷的每一道拆成独立 action。
- **收刀硬直**：P1 收刀硬直 1.2s 作为对应 action 的 `RECOVERY` 段；`boss_action_finished` 在 1.2s 结束后发出。
- **力竭**：P2 冲击波后的力竭 2.0s 是冲击波 action 结束后的弱点状态 `FORCE_EXHAUSTED`，不是新 action；`boss_action_finished(p2_shockwave)` 在冲击波施放/收招结束时发出，力竭窗口不重复发 action 结束事件。
- **阶段切换优先于新招**：一旦 `phase_switch_pending` 置位，当前 action 结束后**不启动任何排队中的下一招**（包括 P1 首次收刀后的召唤），直接提交阶段切换。
- **HP 归零例外**：HP 归零时不等待普通 recovery，直接进入 `FINISHING`，发 `boss_finish_started`；补刀完成后发 `boss_demo_finished`，走独立 `demo_finish` 音频事件。

### 1.2.1 与 05 v0.2 对齐的边界默认建议（待 02/05/partner 确认）

| 议题 | 03 默认建议 | 状态 |
|---|---|---|
| 状态机退出 / 硬直恢复结束 | “当前招式结束”的唯一门 = 当前 action 的 `RECOVERY` 计时结束并退出到 `IDLE`；P1 收刀硬直 1.2s 计入该 `RECOVERY`；符剑三连/三雷/召唤/冲击波均按完整一招计；动画尾帧、最后一个 hitbox 消失、既有 projectile 清空都不另设第二道门 | **待 02/05/partner 确认** |
| 残留弹道是否阻塞 | 默认**不阻塞**：阶段音频只看状态机退出/恢复结束；本招已生成的符剑/雷等 `residual_projectiles` 独立销毁，不延迟 `boss_action_finished`、`boss_phase_committed` 或 0.25s 交叉淡化/stinger | **待 02/05 确认**；若要等清空需另立变更 |
| hitstop 是否暂停 recovery | 默认**暂停**：hitstop 冻结帧内 recovery 计时不推进，不发 `boss_action_finished`、不切阶段音频；hitstop 结束解冻后继续计时并照常发事件 | **待 02/05/partner 确认**；若 partner 采用“表现冻结但逻辑继续”需显式登记为替代方案 |
| 游戏暂停 / 系统暂停是否暂停 recovery | 默认**暂停**：暂停期间 recovery 不推进、不发 `boss_action_finished`/`boss_phase_committed`、不执行 0.25s 切歌；恢复后继续；场景卸载直接清 pending，不补发 | **待 partner 确认**（与 Godot `process_mode`/暂停实现相关，当前未验证） |
| 阶段切换触发与音频 | 按 D32/05 v0.2：HP≤420 且当前招式结束后才做 0.25s 交叉淡化/stinger；AudioManager 只认 `boss_phase_committed`，`boss_phase_switch_pending` 只挂起；不打断当前招式 | D32 已定；细节待 05/partner 确认 |

### 1.3 事件与信号表

| 事件/信号 | 负载 | 发出时机 | 监听方 | 备注 |
|---|---|---|---|---|
| `boss_action_started` | `action_id, phase, action_type` | 离开 `IDLE` 进入 `WINDUP` | Audio/QA/调试日志 | 每个 action 一次 |
| `boss_action_state_changed` | `action_id, prev_state, next_state` | 任一状态切换 | QA/调试日志 | 含 `RECOVERY→IDLE` |
| `boss_phase_switch_pending` | `target_phase, hp, threshold_hp` | P1 血量首次 ≤420 | AudioManager/QA | **只挂起，不切音频** |
| `boss_action_finished` | `action_id, phase, reason=recovery_end` | §1.2 四条件全满足 | AudioManager/QA | 每个 action 恰好一次 |
| `boss_phase_committed` | `phase, source_action_id` | `boss_action_finished` 同帧或下一帧 | AudioManager/QA | 音频以本事件为准，不按血量猜；D32 0.25s 交叉淡化/stinger |
| `boss_hurtbox_invuln_changed` | `is_invulnerable, reason` | 无敌帧/D20 冲击波施放期间 | QA/表现 | 仅通知，不驱动阶段音频 |
| `boss_finish_started` | `hp=0` | HP 归零进入补刀 | AudioManager/QA | 不等普通 recovery |
| `boss_demo_finished` | `finish_reason` | 1 键补刀完成 | AudioManager/总控/QA | demo 结束 |

### 1.4 阶段切换流程（P1→P2）

1. 伤害结算后 HP 首次 ≤420：Boss 置 `phase_switch_pending = P2`，发 `boss_phase_switch_pending(P2, hp, 420)`；当前 action 继续走完 `ACTIVE → RECOVERY`，不改变阶段音频。
2. action 结束：按 §1.2 发 `boss_action_finished(action_id)`；清除 `phase_switch_pending`。
3. 同帧/下一帧发 `boss_phase_committed(P2, source_action_id)`；此后才允许启动 P2 动作。
4. AudioManager 只监听 `boss_phase_committed` 执行 P2 音频切换（D32：0.25s 交叉淡化/stinger，不打断当前招式）；`boss_phase_switch_pending` 仅用于内部挂起/去重。

### 1.5 边界用例与验收

| 用例 | 预期 |
|---|---|
| 符剑三连第 2 段命中跨过 420 | 继续完成第 3 段 + recovery；只发一次 `boss_action_finished(p1_sword_combo)`，随后 `boss_phase_committed(P2)` |
| 收刀硬直期间跨过 420 | 等 1.2s recovery 结束再提交 P2；不提前切音频 |
| 首次收刀前已跨 420 | 本次 action 结束后直接提交 P2，**不执行**排队中的召唤散兵×2 |
| 三雷/召唤中途跨阈值 | 按完整一次施法 action 结束；不拆成单道雷/单个散兵 |
| P2 冲击波施放中 HP 归零 | 可进入 `FINISHING`，不等冲击波 recovery；发 `boss_finish_started` → 补刀 → `boss_demo_finished` |
| 力竭 2.0s 内 HP 归零 | 同上，直接补刀收尾；不再启动 P3 |
| 暂停/hitstop | 默认暂停 recovery：冻结/暂停期间不推进、不发 finished、不切音频；恢复后继续；待 02/05/partner 确认 §1.2.1 |
| 场景卸载/重开 | 清除 pending、断开信号；不残留上一场 audio 回调 |

验收日志至少记录：`timestamp, action_id, phase, state_from, state_to, hp, threshold, pending_phase, event_name`。验收标准：每个 action 的 `boss_action_finished` 恰好 1 次；`boss_phase_committed(P2)` 恰好 1 次；HP 归零不触发 P2 切歌后再切收尾的重复事件；P2 音频只在当前招式结束后开始 0.25s 淡化/stinger，不打断当前招式（D32）。

### 1.6 待确认

- 02/05/partner：确认 §1.2.1 的默认建议——状态机退出/恢复结束为唯一门、残留弹道不阻塞、hitstop/游戏暂停默认暂停 recovery；如不同意，选替代方案并登记回退。
- 02/05：力竭 2.0s 是否要等完才允许收尾（本契约按 D19：HP0 直接补刀，不等待；若需演出另议）。
- Partner：实现载体（signal/EventBus）、hitstop/暂停的具体计时实现待 Godot 版本与代码解冻后确认（当前未验证）。

---

## 第 2 页 常驻 AudioManager 接口卡

### 2.1 定位与所有权

- **定位**：常驻音频服务，跨场景保活；关卡/Boss 只发语义事件，不直接持有播放器节点。
- **所有权**：05 给 cue 清单、BGM/环境/Stinger 及淡入淡出/循环点；04 给总线映射、音量设置与 UI 音效清单；partner 负责实现；03 只定义接口与验收。
- **v0.2 口径**：D31 引擎为 Godot `AudioServer`/`AudioStreamPlayer`，不引入 Unity AudioMixer/Wwise/FMOD；D29 Boss 音乐只做 P1/P2 两层 stem、不做 P3；D30 探索 BGM 为 1 条主题 + village/camp/night 3 个 mix；D32 阶段切换 0.25s 交叉淡化/stinger、不打断当前招式；D33 demo 无配音，Boss 台词只做文字/字幕。
- **未验证**：Godot 实际版本/路径、autoload 是否采用、由谁实现、场景切换行为、`AudioStreamPlayer` 节点组织、`process_mode` 均待 partner 确认。

### 2.2 架构草案

```text
Autoload: AudioManager（跨场景常驻，未验证）
 ├─ BGMPlayer（当前/淡出双播放器，crossfade）
 ├─ AmbientPlayer（可选）
 ├─ SFXPool（多个 2D/非定位 SFX 播放器）
 └─ UIPlayer（暂停菜单/按钮，暂停时仍可播）
```

- 音频节点挂在 AudioManager 下，不挂在关卡场景树；关卡卸载不销毁播放器。
- 关卡/Boss 通过 signal 或方法调用交互；AudioManager 不反向持有关卡节点引用，避免场景卸载后的悬空调用。
- P1/P2 两层 Boss stem 可按 05 的 cue/混音方案做成同轨切换或双播放器，具体由 05/partner 定。
- 总线最低集合建议：`Master`、`Music`、`SFX`、`UI`；是否加 `Ambient` 由 04/05 定。总线名与设置键名按 D28 与 05 对齐、以 04 规格为准。

### 2.3 方法与信号

| 接口 | 参数 | 行为 | 备注 |
|---|---|---|---|
| `play_bgm` | `cue_id, fade_ms, loop=true` | 切 BGM；同 cue 不重启；不同 cue 交叉淡入淡出 | cue_id 以 05 清单为准 |
| `play_ambient` | `cue_id, fade_ms` | 切环境层；无 cue 则淡出 | 可为空 |
| `stop_bgm` | `fade_ms` | 淡出当前 BGM | demo 结束/切场 |
| `play_sfx` | `cue_id, bus="SFX", pitch_jitter=0` | 非定位/2D 音效；池耗尽时丢最旧或拒绝 | 池大小 05/partner 定 |
| `play_ui_sfx` | `cue_id` | 走 UI 总线，暂停时仍播放 | 04 给清单 |
| `duck` / `restore` | `bus, duck_db, attack_ms, release_ms` | 过场/补刀时压低 Music/Ambient | 05 给参数 |
| `set_bus_volume` | `bus, linear_0_1` | 应用 04 设置，不负责持久化 | 设置保存归 04 |
| `set_master_mute` | `bool` | 全局静音 | 非暂停 |
| `pause_game_audio` / `resume_game_audio` | — | 暂停/恢复游戏音，保留 UI 总线 | 菜单行为 04 定 |
| `scene_entered` | `scene_id` | 按场景请求 BGM/环境；同 cue 不重启 | 场景切换入口 |
| `request_phase_audio` | `phase_id, source_action_id` | 仅在 `boss_phase_committed` 后执行阶段切歌；D32 0.25s 交叉淡化/stinger | 不按 HP 阈值直接调用；不打断当前招式 |

信号：

- `bgm_changed(cue_id, fade_ms)`：调试/QA 追踪。
- `cue_missing(cue_id, context)`：资源缺失上报 05/06，不崩溃。
- `pending_phase_cleared(reason)`：场景卸载/取消时清理。

### 2.4 Boss 阶段切换与场景切换

**阶段切换**：

1. 收到 `boss_phase_switch_pending(target_phase)`：只记录 `pending_phase`，不切歌。
2. 收到 `boss_action_finished`：不直接切歌；等待权威 `boss_phase_committed`。
3. 收到 `boss_phase_committed(phase)`：若与 `pending_phase` 一致，调用 `request_phase_audio(phase)` 做 0.25s crossfade/stinger（D32）；清 pending；重复/迟到事件忽略并记日志。
4. 收到 `boss_finish_started`：按 05 cue 压低/停止 Boss BGM 并播补刀/收尾提示；收到 `boss_demo_finished` 后淡出/切结束曲。

> 05 v0.2 对齐默认（待 02/05/partner 确认）：只在状态机退出/恢复结束后切阶段音频；残留弹道不阻塞；hitstop/游戏暂停若冻结 recovery，则期间不切歌，解冻后按 `boss_phase_committed` 执行 0.25s crossfade/stinger。

**场景切换**：

- 关卡切换时旧场景先断连，再 `scene_entered(new_scene)`；AudioManager 自身不销毁。
- 若新场景请求与当前相同 cue_id，保持播放不重启；不同则 crossfade；fade 时长由 05 给。
- 探索 BGM 按 D30 的 3 个 mix（village/camp/night）随场景切换；具体 cue_id 与淡化时长以 05 清单为准。
- Boss 音乐按 D29 只使用 P1/P2 两层 stem，不制作 P3；Boss 死亡重置 P1 600（D10/D22）时，BGM 应回到 P1 stem；从检查点复活时是续播还是回 P1 由 05/02 定，默认“与当前 Boss 阶段一致”。
- demo 无配音（D33）；不接 voice cue，张角台词只走文字/字幕。

### 2.5 缺失资源与设置

- `cue_id` 不存在：发 `cue_missing`，保留当前 BGM/静默，不抛错、不卡流程；QA 可据此记占位缺口。
- D28 设置含音乐/音效/语言/震动/左右手/画质/隐私/广告偏好 + 3 项无障碍；总线名与 05 对齐；AudioManager 只负责音乐/音效/UI 总线的音量应用，不读写存档或其他设置。
- 05 未提供最终音频前，所有 cue 必须允许空占位并走同一接口。
- 响度/循环点按 05 首轮 LUFS/峰值建议（D34），2–4GB Android 实测后续回填，不作为本接口前置。

### 2.6 验收

1. 连续切 5 个场景/重开，无重复播放器、无旧场景回调。
2. 血量跨 420 但招式未结束：音频不提前切；`boss_phase_committed` 后恰好切一次，0.25s 交叉淡化/stinger，不打断当前招式（D32）。
3. 暂停菜单打开/关闭：UI 音正常，游戏音按 04 定义暂停/恢复。
4. 任意 cue 缺失：流程不崩，`cue_missing` 有记录。
5. 补刀/结束：Boss BGM 按 05 cue 收束，不残留循环；无 P3 stem，无 voice cue。
6. Boss 重置 P1 600：BGM 回到 P1 stem，不残留 P2 stem（D10/D22/D29）。

### 2.7 待确认

- Partner：Godot 版本/路径、autoload 是否采用、谁实现、场景切换行为、暂停/hitstop 对音频的影响、P1/P2 stem 实现方式。
- 05：cue 清单/ID、0.25s 交叉淡化/stinger 的具体素材与回退、循环点、duck 参数、缺失占位。
- 04：D28 总线名称/设置键/UI 音效清单、暂停菜单行为、20:9 安全区下的 UI 音频触发。

---

## 第 3 页 检查点 / 重生参数表

> 本页按 v0.2 D09/D10/D22/D26 更新：D10 已采用 1-2 精英前 `x≈7.0`、1-3 房顶前 `x≈4.1` 两处新增检查点与 Boss 门外检查点；D10/D22 明确满血 + 重置敌人、Boss 死亡重置 P1 600 HP。精确坐标/触发体/敌人重置范围仍标“**关卡解冻后确认**”，当前不视为关卡已实现。

### 3.1 坐标与检查点

| ID | 场景 | x（屏） | x（px） | 类型 | 说明 |
|---|---|---:|---:|---|---|
| CP-1-1-START | 1-1 | 0 | 0 | 关卡起点 | 1-1 无检查点；每关 2 次复活、原地 1 心复活、用完后回检查点满血重开（D09/D22）；demo 无广告追加（D09/D26） |
| CP-1-2-START | 1-2 | 0 | 0 | 关卡起点 | 初始重生点 |
| CP-1-2-7.0 | 1-2 | ≈7.0 | ≈13440 | **检查点（D10）** | 1-2 精英校场前；满血 + 重置敌人（D10）；精确坐标/触发体待关卡解冻后确认 |
| CP-1-3-START | 1-3 | 0 | 0 | 关卡起点 | 初始重生点 |
| CP-1-3-4.1 | 1-3 | ≈4.1 | ≈7872 | **检查点（D10）** | 1-3 房顶前；满血 + 重置敌人（D10）；精确坐标/触发体待关卡解冻后确认 |
| CP-1-3-5.7 | 1-3 | ≈5.7 | ≈10944 | **存档点** | 既有存档点约 5.62–5.79 屏（10790–11123px）；精确触发区待关卡解冻后确认；R-010 回退时可按“只保留存档点”处理 |
| CP-BOSS-ENTRY | Boss 门外（1-3 城门 / 1-Boss 入口归属待确认） | 待确认 | 待确认 | Boss 门外检查点（D10） | Boss 死亡重置 P1 600 HP（D10/D22）；精确位置与所属场景待关卡解冻后确认 |

### 3.2 触发与重置矩阵

| 检查点 | 触发方式 | 重生位置 | 敌人重置 | 精英/Boss 重置 | 机关/弹道 | 玩家状态 | 存档 |
|---|---|---|---|---|---|---|---|
| 1-2 x≈7.0 | 自动经过/交互待 02/04 定；若为交互按 D24：靠近提示+点交互键 | 7.0 屏附近安全地面（精确待确认） | 重置敌人（D10）；具体哪些小怪/是否复活待 02 明确 | 精英 HP/位置重置 | 清飞行物/临时召唤（具体待 partner） | 满血（D10/D22）；倒转 CD/连段/无敌帧按 D22 与 partner | 自动槽由 04 定 |
| 1-3 x≈4.1 | 自动经过/交互待 02/04 定；交互按 D24 | 4.1 屏前安全地面（精确待确认） | 重置敌人（D10）；房顶段敌人范围待 02 明确 | 不涉及 | 清弹道；清坠落状态 | 满血（D10/D22）；其余同上 | 自动槽由 04 定 |
| 1-3 ~5.7 | 存档点交互按 D24（靠近提示+点交互键）；自动存档时点由 04 定 | 5.7 屏存档点（精确触发区待确认） | 重置敌人（D10）；城门前/后续范围待 02 明确 | Boss 未进入 | 清弹道；补给/存档状态保留策略待确认 | 满血（D10/D22）；其余同上 | schemaVersion=1 自动槽（D21） |
| Boss 入口 | Boss 门外检查点（D10） | Boss 入口（精确位置待确认） | 无常规小怪；P1 召唤物清除 | Boss HP 重置 P1 600（D10/D22）；P1 召唤物清除 | 封门、横梁、经幡状态重置 | 满血（D10/D22）；其余同上 | 自动槽由 04 定 |

**D09/D22 复活规则（已生效）**：每关 2 次复活，不跨关累计；demo 无广告追加复活；死亡可在原地 1 心复活；复活次数用完后回最近检查点满血重开；Boss 死亡重置 Boss HP 到 P1 600。D26 的 1 个复活占位按钮只显示“正式版开放” toast，不发奖，不增加复活次数。

统一重置项（D10 已定“满血+重置敌人”，实现细节待 partner/02 确认）：

- 玩家：满血（D10/D22）；位置、速度、朝向、受击/无敌帧、连段计数、倒转冷却是否清零由 partner 确认。
- 场景：敌人重置（D10）；精英动作状态、Boss 阶段/HP、飞行物、地刺/坠落状态、可破坏物（经幡）、补给/隐藏点是否已取由 02/partner 明确。
- 音频：Boss 死亡重置 P1 600 时 BGM 回 P1 stem（D29）；与第 2 页 AudioManager 衔接。

### 3.3 584px 屋顶缺口两套参数对照

| 方案 | 缺口 | 换算格 | 适用来源 | 验收条件 |
|---|---:|---:|---|---|
| A（当前 D15） | 584px | ≈6.08 格 | 默认口径 D15；骨架换算约 585px（取 584） | 不用倒转不能通过；用倒转可过；失败坠落有重生；不卡死 |
| B（回退 R-015） | 346px | ≈3.60 格 | R-015 回退值 | 同上；需重新验证“不用倒转不能通过”是否仍成立 |

**D06 验收口径**：demo 采用“1 个硬门槛（屋顶缺口）+ 1 次自愿使用”；完整版再补第二个硬门槛，demo 不加第二个硬断口。

**下方碰撞/重生两种情形**（关卡解冻后由 02/partner 确认）：

1. 屋顶下建筑体为实体墙：缺口下是死巷，必须放坠落重生触发，避免卡死；重生点回最近检查点（D22）或 1-3 起点（待 02 定）。
2. 屋顶下建筑体不参与碰撞：地面可绕过缺口，584px 不再是“唯一硬门槛”；需补地面阻挡/深坑/墙，或修改验收口径；D06 的 1 个硬门槛需重新指定。

验收补充：

- 触发坠落重生后建议 3s 内回到可继续位置（具体由 02 定）；不重复扣血；不触发多次重生；不把玩家卡进墙内。
- 普通跳横向射程需 partner 实测后回填；当前代码/关卡待定，无法执行实际回归。

### 3.4 待确认

- **T2-06 保持待定**：检查点自动经过还是按 D24 交互、敌人/精英/机关/补给的重置范围、精确 x、584px 缺口碰撞与坠落重生均不在本轮冻结；待关卡解冻后由 02/04/partner 一起确认。
- 02/partner：D10 已采用的两处新增检查点精确坐标/触发体；自动经过还是交互；重生后敌人重置的具体范围；584px 还是 R-015 346px；屋顶下建筑体碰撞与坠落重生。
- Partner：普通跳横向射程实测；重生后倒转 CD/连段/无敌帧/弹道清理；坠落重生触发体积。
- 04：1 个自动槽的写档时点（检查点/场景切换/退出）、触发方式、存档覆盖范围；D21 schemaVersion=1。
- 所有精确坐标/触发区：**关卡解冻后确认**。

---

## 第 4 页 存档原子写入 / debug_ad_stub / interact_requested 接口卡

### 4.1 存档原子写入契约

**所有权**：04 定 schema/版本/路径/备份策略/损坏档 UI；partner 实现；03 只定调用契约、错误码和验收；不改存档实现。  
**v0.2 口径（D21）**：1 个自动槽；`schemaVersion=1`；原子写入 + `.bak` + 损坏回退；demo 不做手动槽；迁移/回滚必须测。D22 的检查点/复活读写此槽，D09 的复活次数不跨关。

接口草案：

```text
save_write(schema_version, payload_bytes) -> SaveResult
save_read() -> SaveReadResult
save_exists() -> bool
save_clear() -> SaveResult（仅调试/重置用；demo 不新增手动槽，是否暴露待 04 定）
```

写入流程（平台 API 未验证）：

1. 内存序列化并按 04 schema 校验（schemaVersion=1）。
2. 在主存档同目录写临时文件 `<save>.tmp`（必要时带进程/时间后缀），写入后 flush/close。
3. 重新读取临时文件并校验版本/长度/校验和/反序列化。
4. 旧主档保留为 `<save>.bak` → 用临时文件替换主档（要求原子/尽量原子；Windows/Android 实际 API 待 partner 确认）。
5. 任一步失败：删除临时文件，保留旧主档与 `.bak`，返回错误码；不得留下半截主档。
6. 启动读取：先读主档；主档缺失/损坏则读 `.bak`；两者均坏返回 `ERR_CORRUPT`，由 04 损坏档 UI 处理。
7. 迁移/回滚：schemaVersion=1 的迁移/回滚流程必须可测；失败时回退到 `.bak` 或 04 定义的默认档。

错误码：

| 错误码 | 含义 | 处理 |
|---|---|---|
| `OK` | 成功 | 返回写入路径/来源 |
| `ERR_IO` | 打开/写入/关闭/替换 IO 失败 | 保留旧档；提示 04 |
| `ERR_VALIDATE` | schema/长度/校验失败 | 丢弃临时文件；保留旧档 |
| `ERR_VERSION` | 版本不兼容 | 交 04 迁移/回滚/提示 |
| `ERR_REPLACE` | 替换主档失败 | 主档/备份至少一份可用 |
| `ERR_NO_SAVE` | 主档与备份均不存在 | 新档 |
| `ERR_CORRUPT` | 主档与备份均损坏 | 04 损坏档 UI |

验收：1 个自动槽、无手动槽；模拟在写临时文件前、写完后、替换前、替换后、清理前断电/杀进程，重启后主档或 `.bak` 至少一份可读；主档永不出现半截内容；失败不删旧档；schemaVersion=1 的迁移/回滚可测；损坏档按 04 UI 恢复/提示（D21）。

待确认：Godot/OS 原子替换能力（待 partner 确认）；备份保留份数；校验和算法；存档目录；写档时点（检查点/场景切换/退出）归 04/02；迁移/回滚测试方案归 04。

### 4.2 debug_ad_stub 契约

**范围（v0.2 D26/D39/D41）**：demo 不接正式广告 SDK、不做 IAP/OAID/广告偏好 SDK；当前只保留 1 个复活占位按钮，点击 toast「正式版开放」，**不发奖**，其余 2 个隐藏；debug 可模拟。07 定合规边界，04 定占位 UI/文案，01/制作人定开关授权，partner 实现。

**可见占位（D26）**：

- 仅 1 个复活占位按钮；点击只显示 toast「正式版开放」，不加载广告、不发奖、不请求网络、不增加复活次数（D09 demo 无广告追加复活）。
- 其余 2 个广告位隐藏；不出现“看视频复活/双倍奖励/粮草押运”等入口（D39）。
- 不接正式广告/IAP/OAID/广告偏好 SDK（D39/D41）；不放广告位 ID。

**debug_ad_stub（仅调试）**：

```text
debug_ad_stub.request(purpose_id, options) -> request_id
signal debug_ad_result(request_id, purpose_id, result, context)
result ∈ {GRANTED, DENIED, CANCELLED, ERROR}
```

行为：

- `debug_flag=false`：入口不显示、stub 不可调用；若被调用返回 `ERROR(DISABLED)`，不弹任何 UI。
- `debug_flag=true`：可通过调试选项/固定结果模拟 `GRANTED/DENIED/CANCELLED/ERROR`；可设 `simulated_delay_ms`；每次请求恰好一次回调；重复 request_id 去重；默认只验证回调，不改变 demo 复活次数（D09）；如确需测试发奖路径，仅在调试场景且需 01/04 授权，不进入正式 demo。
- 不发起任何网络请求、不加载广告 SDK、不接 OAID/广告偏好 SDK、不出现正式广告位 UI（D39/D41）；不使用广告位 ID。
- 日志字段：时间、build、debug_flag、purpose_id、request_id、result、耗时；不记录隐私数据。
- stub 不直接改存档；是否给奖励由游戏逻辑处理，且正式 demo 不因占位按钮增加复活。

验收：可见占位只有 1 个复活按钮，点击只出现「正式版开放」且不发奖/不增复活；其余 2 个隐藏；关闭 debug 时无调试入口且无 SDK/网络；打开 debug 后四种结果稳定复现；重复点击不双发奖励；日志可读；冷启动后开关不误开；release 不暴露 debug 入口。

待确认：调试开关来源（构建配置/隐藏入口/调试面板，01/04）；`purpose_id` 冻结清单（04/07）；`CANCELLED` 是否必需；调试发奖是否允许（01/04）；日志落点（04/07）；占位文案与 toast 细节（04/07，D26 已固定“正式版开放”）。

### 4.3 interact_requested 契约

**所有权（v0.2 D24/D25/D27）**：04 定输入 action 名、键鼠/手柄/触屏映射、提示 UI 与文案；partner 定检测方式（Area2D 或距离——未验证）与优先级仲裁；02 定交互规则；03 定事件 schema 与验收。  
**v0.2 口径**：D24 靠近出现提示，再点交互键；不做“直接点物件”。D25 仅简体中文提示，英文留后续。D27 提示 UI 按 2400×1080（20:9）安全区锚定、1920×1080 回退，不裁切玩法。

接口草案：

```text
register_interactable(id, {prompt_key, priority, one_shot, enabled})
unregister_interactable(id)
signal interaction_available_changed(interactable_id, available, prompt_key)
signal interact_requested(interactable_id, interactor_id)
```

规则：

- 靠近/进入检测范围才发 `available=true` 并显示提示；离开/禁用/已消耗发 `false` 并隐藏提示。
- 按 04 的 `interact` action（名称暂定）触发；一次按下只发一次 `interact_requested`，长按不连发，除非 02 明确某交互为 hold。
- 不做“直接点物件”交互入口（D24）；触屏同样走交互键/提示按钮，不直接点场景物件，具体映射由 04 定。
- 多个交互物重叠：先比 `priority`，再比距离/稳定注册顺序；具体优先级表由 02/04 定。
- 关卡卸载前 `unregister`；场景切换后不得保留旧 handler。
- 示例（`id` 为草案，最终由关卡解冻后确认）：`1-3_save`（~5.7 屏）、`1-3_supply`（5.12–5.28 屏）、`1-1_well_locked`（锁定不可交互）、`1-2_cart_pickup`（若需手动交互）。

验收：靠近才出现提示（20:9 安全区不遮挡、不裁切）；离开/不可用无提示无事件；不点物件直接触发；按一次恰好一次；重叠只触发最高优先级；长按不连发；场景切换无旧事件；读档/重生后交互状态与存档一致；仅简体中文（D25）。

待确认：输入 action 名与触屏/手柄映射（04）；提示键位/位置/安全区（04，D27）；检测形状/范围（partner）；交互优先级与 hold 规则（02/04）；Area2D vs 距离判定（partner，未验证）。

---

## 共同未验证项（四页共用）

- Godot 实际版本、可执行文件路径、autoload 实现、文件原子替换、Area2D：**未验证**（待 partner 确认）；D31 已定引擎方向为 Godot `AudioServer`/`AudioStreamPlayer`，不引入 Unity AudioMixer/Wwise/FMOD。
- 代码/关卡待定，尚无首个可玩基线；不执行实际回归/真机测试。
- 本文件仅纸面契约；代码/关卡解冻前不写实现、不搭关卡、不改源文件；取消硬日历截止，不按日期压缩质量（默认口径 v0.2）。
