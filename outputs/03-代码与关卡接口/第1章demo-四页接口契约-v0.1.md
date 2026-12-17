# 第 1 章 demo 四页接口契约 v0.1

> 线程：03-代码/关卡接口  
> 日期：2026-12-15  
> 范围：第 1 章 demo（1-1、1-2、1-3、张角 P1/P2）纸面契约；不写游戏代码、不搭正式关卡、不改源文件。  
> 共同前提：代码与关卡继续待定；Godot 版本/路径及 autoload、音频、原子替换、Area2D 能力均标“**未验证**”（X-11/H-01）；R3 所需首个可玩快照尚不存在（X-10/H-02）。本文件只给接口、参数、验收与问题，不视为实现已确认。

---

## 第 1 页 BossAction / BossPhaseSwitch 事件契约

### 1.1 适用范围与冻结口径

- 适用：1-Boss 张角 P1/P2；P3 不做（D19）。
- P1：600→420（100–70%）；符剑三连每段 1 心；收刀硬直 1.2s；首次收刀后召唤散兵×2；无强制能力（D17）。
- P2：420→0（D19 取消 P3）；三雷 0.9s 预警、1 心/道；冲击波 1 心、0.35 屏高、700px/s、0.8s 预警；雷甲 90% 全程生效；力竭 2.0s；踩头 60；6±1 窗口；TTK 60–80s（D18）；冲击波施放期间 Boss 无敌；`×3 破防`=踩头 20→60；不做独立破防条（D20）。
- 收尾：HP 归零 → 1 键补刀 → demo 结束（D19）。

### 1.2 唯一“当前招式结束”定义

Boss 动作采用 `BossAction` 状态机：`IDLE → WINDUP → ACTIVE → RECOVERY → IDLE`。  
**“当前招式结束”唯一判定**：当且仅当当前 `BossAction` 满足以下全部条件时，发出一次 `boss_action_finished(action_id)`：

1. 当前 action 已进入 `RECOVERY` 且 recovery 计时走完；
2. 该 action 不会再由任何分段/延迟触发器生成新 hitbox 或新 projectile；
3. 没有已排队的下一段或下一招（`queued_next_action = none`）；
4. 状态切回 `IDLE`。

补充语义：

- **既有残留弹道不阻塞 action 结束**：本招已经生成的符剑/雷等 projectile 可以仍在场；它们单独计数 `residual_projectiles`，不延后 `boss_action_finished`。若 05/02 要求等残留弹道清空再切音频，必须另行冻结，不改本定义。
- **多段招式按完整一招计**：符剑三连（3 段）为 1 个 action；三雷（3 道）为 1 个 action；召唤散兵×2 为 1 个 action；冲击波为 1 个 action。不得把符剑三连的每一段或三雷的每一道拆成独立 action。
- **收刀硬直**：P1 收刀硬直 1.2s 作为对应 action 的 `RECOVERY` 段；`boss_action_finished` 在 1.2s 结束后发出。
- **力竭**：P2 冲击波后的力竭 2.0s 是冲击波 action 结束后的弱点状态 `FORCE_EXHAUSTED`，不是新 action；`boss_action_finished(p2_shockwave)` 在冲击波施放/收招结束时发出，力竭窗口不重复发 action 结束事件。
- **阶段切换优先于新招**：一旦 `phase_switch_pending` 置位，当前 action 结束后**不启动任何排队中的下一招**（包括 P1 首次收刀后的召唤），直接提交阶段切换。
- **HP 归零例外**：HP 归零时不等待普通 recovery，直接进入 `FINISHING`，发 `boss_finish_started`；补刀完成后发 `boss_demo_finished`，走独立 `demo_finish` 音频事件。

### 1.3 事件与信号表

| 事件/信号 | 负载 | 发出时机 | 监听方 | 备注 |
|---|---|---|---|---|
| `boss_action_started` | `action_id, phase, action_type` | 离开 `IDLE` 进入 `WINDUP` | Audio/QA/调试日志 | 每个 action 一次 |
| `boss_action_state_changed` | `action_id, prev_state, next_state` | 任一状态切换 | QA/调试日志 | 含 `RECOVERY→IDLE` |
| `boss_phase_switch_pending` | `target_phase, hp, threshold_hp` | P1 血量首次 ≤420 | AudioManager/QA | **只挂起，不切音频** |
| `boss_action_finished` | `action_id, phase, reason=recovery_end` | §1.2 四条件全满足 | AudioManager/QA | 每个 action 恰好一次 |
| `boss_phase_committed` | `phase, source_action_id` | `boss_action_finished` 同帧或下一帧 | AudioManager/QA | 音频以本事件为准，不按血量猜 |
| `boss_hurtbox_invuln_changed` | `is_invulnerable, reason` | 无敌帧/D20 冲击波施放期间 | QA/表现 | 仅通知，不驱动阶段音频 |
| `boss_finish_started` | `hp=0` | HP 归零进入补刀 | AudioManager/QA | 不等普通 recovery |
| `boss_demo_finished` | `finish_reason` | 1 键补刀完成 | AudioManager/总控/QA | demo 结束 |

### 1.4 阶段切换流程（P1→P2）

1. 伤害结算后 HP 首次 ≤420：Boss 置 `phase_switch_pending = P2`，发 `boss_phase_switch_pending(P2, hp, 420)`；当前 action 继续走完 `ACTIVE → RECOVERY`，不改变阶段音频。
2. action 结束：按 §1.2 发 `boss_action_finished(action_id)`；清除 `phase_switch_pending`。
3. 同帧/下一帧发 `boss_phase_committed(P2, source_action_id)`；此后才允许启动 P2 动作。
4. AudioManager 只监听 `boss_phase_committed` 执行 P2 音频切换；`boss_phase_switch_pending` 仅用于内部挂起/去重。

### 1.5 边界用例与验收

| 用例 | 预期 |
|---|---|
| 符剑三连第 2 段命中跨过 420 | 继续完成第 3 段 + recovery；只发一次 `boss_action_finished(p1_sword_combo)`，随后 `boss_phase_committed(P2)` |
| 收刀硬直期间跨过 420 | 等 1.2s recovery 结束再提交 P2；不提前切音频 |
| 首次收刀前已跨 420 | 本次 action 结束后直接提交 P2，**不执行**排队中的召唤散兵×2 |
| 三雷/召唤中途跨阈值 | 按完整一次施法 action 结束；不拆成单道雷/单个散兵 |
| P2 冲击波施放中 HP 归零 | 可进入 `FINISHING`，不等冲击波 recovery；发 `boss_finish_started` → 补刀 → `boss_demo_finished` |
| 力竭 2.0s 内 HP 归零 | 同上，直接补刀收尾；不再启动 P3 |
| 暂停/hitstop | recovery 计时是否暂停需 partner/02 确认；验收要求“暂停期间不误发 finished” |
| 场景卸载/重开 | 清除 pending、断开信号；不残留上一场 audio 回调 |

验收日志至少记录：`timestamp, action_id, phase, state_from, state_to, hp, threshold, pending_phase, event_name`。验收标准：每个 action 的 `boss_action_finished` 恰好 1 次；`boss_phase_committed(P2)` 恰好 1 次；HP 归零不触发 P2 切歌后再切收尾的重复事件。

### 1.6 待确认

- 02/05：力竭 2.0s 是否要等完才允许阶段音频/收尾（本契约默认：力竭不阻塞，HP0 直接补刀）。
- Partner：hitstop/暂停是否暂停 recovery；实现载体（signal/EventBus）待 Godot 版本与代码解冻后确认。

---

## 第 2 页 常驻 AudioManager 接口卡

### 2.1 定位与所有权

- **定位**：常驻音频服务，跨场景保活；关卡/Boss 只发语义事件，不直接持有播放器节点。
- **所有权**：05 给 cue 清单、BGM/环境/Stinger 及淡入淡出/循环点；04 给总线映射、音量设置与 UI 音效清单；partner 负责实现；03 只定义接口与验收。
- **未验证**：Godot autoload 是否采用、由谁实现、场景切换行为、`AudioStreamPlayer` 节点组织、`process_mode` 均以 partner 回复为准（T-05/X-11/H-01）。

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
- 总线最低集合建议：`Master`、`Music`、`SFX`、`UI`；是否加 `Ambient` 由 04/05 定。总线和设置键名以 04 规格为准。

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
| `request_phase_audio` | `phase_id, source_action_id` | 仅在 `boss_phase_committed` 后执行阶段切歌 | 不按 HP 阈值直接调用 |

信号：

- `bgm_changed(cue_id, fade_ms)`：调试/QA 追踪。
- `cue_missing(cue_id, context)`：资源缺失上报 05/06，不崩溃。
- `pending_phase_cleared(reason)`：场景卸载/取消时清理。

### 2.4 Boss 阶段切换与场景切换

**阶段切换**：

1. 收到 `boss_phase_switch_pending(target_phase)`：只记录 `pending_phase`，不切歌。
2. 收到 `boss_action_finished`：不直接切歌；等待权威 `boss_phase_committed`。
3. 收到 `boss_phase_committed(phase)`：若与 `pending_phase` 一致，调用 `request_phase_audio(phase)` 做 crossfade；清 pending；重复/迟到事件忽略并记日志。
4. 收到 `boss_finish_started`：按 05 cue 压低/停止 Boss BGM 并播补刀/收尾提示；收到 `boss_demo_finished` 后淡出/切结束曲。

**场景切换**：

- 关卡切换时旧场景先断连，再 `scene_entered(new_scene)`；AudioManager 自身不销毁。
- 若新场景请求与当前相同 cue_id，保持播放不重启；不同则 crossfade；fade 时长由 05 给。
- Boss 入口、死亡重试、从检查点复活时 BGM 是继续、重置到 P1 还是按检查点分段，需 02/05 明确；默认“同场景同 cue 不重启”。

### 2.5 缺失资源与设置

- `cue_id` 不存在：发 `cue_missing`，保留当前 BGM/静默，不抛错、不卡流程；QA 可据此记占位缺口。
- 04 设置启动时写一次总线音量；设置变更时调用 `set_bus_volume`；AudioManager 不直接读写存档。
- 05 未提供最终音频前，所有 cue 必须允许空占位并走同一接口。

### 2.6 验收

1. 连续切 5 个场景/重开，无重复播放器、无旧场景回调。
2. 血量跨 420 但招式未结束：音频不提前切；`boss_phase_committed` 后恰好切一次。
3. 暂停菜单打开/关闭：UI 音正常，游戏音按 04 定义暂停/恢复。
4. 任意 cue 缺失：流程不崩，`cue_missing` 有记录。
5. 补刀/结束：Boss BGM 按 05 cue 收束，不残留循环。

### 2.7 待确认

- Partner：autoload 是否采用、谁实现、场景切换行为、暂停/hitstop 对音频的影响（T-05）。
- 05：cue 清单/ID、crossfade 时长、循环点、duck 参数、缺失占位。
- 04：总线名称/设置键/UI 音效清单、暂停菜单行为。

---

## 第 3 页 检查点 / 重生参数表

> 本页只列位置与重置参数；复活次数、扣心、检查点规则以 D09/D22/D26 及 02/04 对齐为准。所有坐标均标“**关卡解冻后确认**”，当前不视为冻结。

### 3.1 坐标与检查点候选

| ID | 场景 | 候选 x（屏） | 候选 x（px） | 类型 | 说明 |
|---|---|---:|---:|---|---|
| CP-1-1-START | 1-1 | 0 | 0 | 关卡起点 | 1-1 无检查点；死亡重生待 02/04 对齐 |
| CP-1-2-START | 1-2 | 0 | 0 | 关卡起点 | 初始重生点 |
| CP-1-2-7.0 | 1-2 | ≈7.0 | ≈13440 | **候选检查点** | 精英校场前；精英场约 7.06 屏起；坐标待关卡解冻后确认 |
| CP-1-3-START | 1-3 | 0 | 0 | 关卡起点 | 初始重生点 |
| CP-1-3-4.1 | 1-3 | ≈4.1 | ≈7872 | **候选检查点** | 房顶段前；屋顶 1 约 4.10 屏起；坐标待关卡解冻后确认 |
| CP-1-3-5.7 | 1-3 | ≈5.7 | ≈10944 | **存档点** | 既有存档点约 5.62–5.79 屏（10790–11123px）；精确触发区待关卡解冻后确认 |
| CP-BOSS-ENTRY | 1-Boss | 0（Boss 场景本地） | 0 | 入口重生点 | 1-3 城门后进入；是否自动存档/重置 Boss 待 02/04 定 |

### 3.2 触发与重置矩阵

| 检查点 | 触发方式 | 重生位置 | 敌人重置 | 精英/Boss 重置 | 机关/弹道 | 玩家状态 | 存档 |
|---|---|---|---|---|---|---|---|
| 1-2 x≈7.0 | 自动经过/交互/待确认 | 7.0 屏附近安全地面（精确待确认） | 精英前小怪是否复活待 02 定 | 精英 HP/位置重置；已死则保持 | 清除飞行物/临时召唤 | 血量/倒转 CD/连段按 D09/D22/D26 与 02/04 | 写档策略归 04 |
| 1-3 x≈4.1 | 自动经过/交互/待确认 | 4.1 屏前安全地面（精确待确认） | 房顶段敌人是否复活待 02 定 | 不涉及 | 清除弹道；清坠落状态 | 同上 | 写档策略归 04 |
| 1-3 ~5.7 | 交互/自动待确认 | 5.7 屏存档点 | 城门前弱散兵/后续是否重置待 02 定 | Boss 未进入 | 清弹道；补给/存档状态保留策略待确认 | 同上 | 04 schema |
| Boss 入口 | 进入 Boss 场 | Boss 场景起点 | 无小怪（除 P1 召唤） | Boss HP 回到 600/P1；P1 召唤物清除 | 封门、横梁、经幡状态重置 | 同上 | 由 04/02 定 |

统一重置项（待 partner 实现、02 确认）：

- 玩家：位置、速度、朝向、受击/无敌帧、连段计数、倒转冷却、是否保留当前血量。
- 场景：敌人位置/HP/仇恨、精英动作状态、Boss 阶段/HP、飞行物、地刺/坠落状态、可破坏物（经幡）、补给/隐藏点是否已取。
- 音频：是否保持 Boss BGM 或回 P1（与第 2 页 AudioManager 衔接）。

### 3.3 584px 屋顶缺口两套参数对照

| 方案 | 缺口 | 换算格 | 适用来源 | 验收条件 |
|---|---:|---:|---|---|
| A（当前 D15） | 584px | ≈6.08 格 | 默认口径 D15；骨架换算约 585px（取 584） | 不用倒转不能通过；用倒转可过；失败坠落有重生；不卡死 |
| B（回退 R-015） | 346px | ≈3.60 格 | R-015 回退值 | 同上；需重新验证“不用倒转不能通过”是否仍成立 |

**下方碰撞/重生两种情形**（关卡解冻后由 02/partner 确认）：

1. 屋顶下建筑体为实体墙：缺口下是死巷，必须放坠落重生触发，避免卡死；重生点回 1-3 起点或最近检查点（待 02 定）。
2. 屋顶下建筑体不参与碰撞：地面可绕过缺口，584px 不再是“唯一硬门槛”；需补地面阻挡/深坑/墙，或修改验收口径。

验收补充：

- 触发坠落重生后 3s 内回到可继续位置；不重复扣血；不触发多次重生；不把玩家卡进墙内。
- 普通跳横向射程需 partner 实测后回填；当前无代码/无首个基线，无法执行 R3 回归（X-10/H-02）。

### 3.4 待确认

- 02：1-2 x≈7.0、1-3 x≈4.1 是否保留为检查点；自动/交互；重生后敌人是否重置；584px 还是 R-015 346px。
- Partner/02：屋顶下建筑体碰撞；坠落重生触发体积；重生点精确坐标；Boss 死亡重置规则。
- 04：存档 schema、触发时点（检查点/场景切换/退出）、存档覆盖范围。
- 所有坐标：**关卡解冻后确认**。

---

## 第 4 页 存档原子写入 / debug_ad_stub / interact_requested 接口卡

### 4.1 存档原子写入契约

**所有权**：04 定 schema/版本/路径/备份策略/损坏档 UI；partner 实现；03 只定调用契约、错误码和验收；不改存档实现。

接口草案：

```text
save_write(schema_version, payload_bytes) -> SaveResult
save_read() -> SaveReadResult
save_exists() -> bool
save_clear() -> SaveResult（仅调试/重置用，是否暴露待 04 定）
```

写入流程（平台 API 未验证）：

1. 内存序列化并按 04 schema 校验。
2. 在主存档同目录写临时文件 `<save>.tmp`（必要时带进程/时间后缀），写入后 flush/close。
3. 重新读取临时文件并校验版本/长度/校验和/反序列化。
4. 备份旧主档 → 用临时文件替换主档（要求原子/尽量原子；Windows/Android 实际 API 待 partner 确认）。
5. 任一步失败：删除临时文件，保留旧主档与备份，返回错误码；不得留下半截主档。
6. 启动读取：先读主档；主档缺失/损坏则读备份；两者均坏返回 `ERR_CORRUPT`，由 04 UI 处理。

错误码：

| 错误码 | 含义 | 处理 |
|---|---|---|
| `OK` | 成功 | 返回写入路径/来源 |
| `ERR_IO` | 打开/写入/关闭/替换 IO 失败 | 保留旧档；提示 04 |
| `ERR_VALIDATE` | schema/长度/校验失败 | 丢弃临时文件；保留旧档 |
| `ERR_VERSION` | 版本不兼容 | 交 04 迁移/提示 |
| `ERR_REPLACE` | 替换主档失败 | 主档/备份至少一份可用 |
| `ERR_NO_SAVE` | 主档与备份均不存在 | 新档 |
| `ERR_CORRUPT` | 主档与备份均损坏 | 04 损坏档 UI |

验收：模拟在写临时文件前、写完后、替换前、替换后、清理前断电/杀进程，重启后主档或备份至少一份可读；主档永不出现半截内容；失败不删旧档。

待确认：Godot/OS 原子替换能力（X-11/H-01）；备份保留份数；校验和算法；存档目录；写档时点（检查点/场景切换/退出）归 04/02。

### 4.2 debug_ad_stub 契约

**范围**：demo 不接正式广告 SDK；调试广告入口仅内部/调试用，默认关闭，release/正式包不可见；07 定合规边界，06 定 QA 复现，01/制作人定开关授权，partner 实现。

接口草案：

```text
debug_ad_stub.request(purpose_id, options) -> request_id
signal debug_ad_result(request_id, purpose_id, result, context)
result ∈ {GRANTED, DENIED, CANCELLED, ERROR}
```

行为：

- `debug_flag=false`：入口不显示、stub 不可调用；若被调用返回 `ERROR(DISABLED)`，不弹任何 UI。
- `debug_flag=true`：可通过调试选项/固定结果模拟 `GRANTED/DENIED/CANCELLED/ERROR`；可设 `simulated_delay_ms`；每次请求恰好一次回调；重复 request_id 去重。
- 不发起任何网络请求、不加载广告 SDK、不出现正式广告位 UI；不使用广告位 ID。
- 日志字段：时间、build、debug_flag、purpose_id、request_id、result、耗时；不记录隐私数据。
- 是否真正给奖励由游戏逻辑按 `GRANTED` 处理；stub 不直接改存档。

验收：关闭开关时入口不存在且无 SDK/网络调用；打开后四种结果都能稳定复现；重复点击不双发奖励；日志可被 06 读取；冷启动后开关不误开。

待确认：调试开关来源（构建配置/隐藏入口/调试面板，01/04）；`purpose_id` 冻结清单（02/07）；`CANCELLED` 是否必需；日志落点（06）；正式广告位继续冻结。

### 4.3 interact_requested 契约

**所有权**：04 定输入 action 名、键鼠/手柄/触屏映射、提示 UI 与文案；partner 定检测方式（Area2D 或距离——未验证）与优先级仲裁；02 定交互规则；03 定事件 schema 与验收。

接口草案：

```text
register_interactable(id, {prompt_key, priority, one_shot, enabled})
unregister_interactable(id)
signal interaction_available_changed(interactable_id, available, prompt_key)
signal interact_requested(interactable_id, interactor_id)
```

规则：

- 只有可用交互物才发 `available=true`；禁用/已消耗发 `false`。
- 按 04 的 `interact` action（名称暂定）触发；一次按下只发一次 `interact_requested`，长按不连发，除非 02 明确某交互为 hold。
- 多个交互物重叠：先比 `priority`，再比距离/稳定注册顺序；具体优先级表由 02/04 定。
- 关卡卸载前 `unregister`；场景切换后不得保留旧 handler。
- 示例（`id` 为草案，最终由关卡解冻后确认）：`1-3_save`（~5.7 屏）、`1-3_supply`（5.12–5.28 屏）、`1-1_well_locked`（锁定不可交互）、`1-2_cart_pickup`（若需手动交互）。

验收：不可用时无提示、无事件；可用时按一次恰好一次；重叠时只触发优先级最高项；长按不连发；场景切换后无旧事件；读档/重生后交互状态与存档一致。

待确认：输入 action 名与触屏/手柄映射（04）；提示键位/位置（04）；检测形状/范围（partner）；交互优先级与 hold 规则（02/04）；Area2D 可行性（X-11/H-01，未验证）。

---

## 共同未验证项（四页共用）

- Godot 实际版本、可执行文件路径、autoload、音频 API、文件原子替换、Area2D：**未验证**（X-11/H-01）。
- 首个可玩快照/构建基线不存在，R3 回退测试当前无法执行（X-10/H-02）。
- 本文件仅纸面契约；代码/关卡解冻前不写实现、不搭关卡、不改源文件。
