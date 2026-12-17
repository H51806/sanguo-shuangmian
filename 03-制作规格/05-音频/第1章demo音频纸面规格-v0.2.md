# 第1章 demo 音频纸面规格 v0.2

> [线程] 05-音频  
> [版本] v0.2（2026-12-15）  
> [修订] v0.2.1 纸面澄清（X2-03）：明确“当前招式结束”=状态机退出/硬直恢复结束；残留弹道不单独延迟；hitstop/暂停是否顺延 recovery 待 partner 确认  
> [性质] 现行纸面规格；吸收并替代音频 v0.1 / v0.1.1 中与默认口径 v0.2 冲突的条款  
> [依据] `../../01-总控/默认口径-v0.2.md:3`（替代 v0.1、取消硬日历、质量优先、Demo 后再锁最终风格）、`:11`（D01）、`:39`（D19）、`:57-64`（D29–D34）、`:94-99`（§9 立即执行顺序）  
> [X2-03 依据] `../../01-总控/第1章问题收集-第二轮-2026-12-15.md:50`（X2-03）、`:74`（§4 第 3 条）；T2-09/T2-10 状态见 `:38-39`  
> [禁区] 本轮不生成音频文件、不写代码、不改根目录文档、不扩配音/P3、不提前锁最终作曲风格

---

## 0. 结论

### 0.1 与默认口径 v0.2 的同步

| 项 | 现行口径 |
|---|---|
| 版本关系 | `01-总控/默认口径-v0.2.md` 已生效，替代 v0.1；本文件为 05 音频现行纸面规格 |
| 日历 | **取消所有硬日历截止**；不按日期砍内容、不按周倒排质量 |
| 质量顺序 | 先完成第 1 章 demo，再依据实际结果锁定最终音乐/音效风格；当前只定占位规格，不做最终作曲 |
| 06 测试/机型/商店、07 商业化 | 暂缓，等首版第 1 章 Demo 后再排；2–4GB Android 实测表保留为后续验收模板，不是当前阻塞项 |
| Boss 阶段 | 600 HP：P1 600→420、P2 420→0；**不实现 P3**；P2 归零后 1 键补刀收尾（D01/D19） |
| Boss 切换 | HP≤420 且当前招式结束后，0.25s 交叉淡化/stinger；不打断当前招式（D32；“当前招式结束”定义见 §4.1.1） |
| 探索 BGM | 方案 A：1 条探索主题 + 3 个 mix（village/camp/night）（D30） |
| 引擎 | Godot `AudioServer`/`AudioStreamPlayer`；不引入 Unity AudioMixer/Wwise/FMOD（D31） |
| 配音 | 无配音；张角台词只走文字/字幕（D33） |
| 响度/循环 | 首轮 LUFS/峰值建议不变；2–4GB Android 实测按 D34 在后续设备环节回填，不达标先降动态 |

### 0.2 占位包状态

占位资产仍为 **38 个，且仅是清单**：BGM 8 个 + SFX 30 个，全部 `PLACEHOLDER_PENDING`。本轮不生成任何 `.wav/.ogg/.mp3` 音频文件；是否制作占位音频仍由制作人授权（T-10）。

---

## 1. 资产清单（38 个占位，仅清单）

### 1.1 BGM 8 个

| 资产 ID | 文件 | 用途 | 目标时长 | 循环 |
|---|---|---|---:|---|
| `MUS_CH1_INTRO` | `mus_ch1_intro.ogg` | 章标题 / IL-1-01 前奏 | 20.87s（8 小节，92 BPM） | 否 |
| `MUS_CH1_VILLAGE` | `mus_ch1_village.ogg` | 1-1 桃园村 mix | 83.48s（32 小节，92 BPM） | 是，整文件循环 |
| `MUS_CH1_CAMP` | `mus_ch1_camp.ogg` | 1-2 黄巾营寨 mix | 83.48s（32 小节，92 BPM） | 是，整文件循环 |
| `MUS_CH1_NIGHT` | `mus_ch1_night.ogg` | 1-3 巨鹿城道 mix | 83.48s（32 小节，92 BPM） | 是，整文件循环 |
| `MUS_CH1_END` | `mus_ch1_end.ogg` | 章末 / IL-1-05 收束 | 41.74s（16 小节，92 BPM） | 否 |
| `MUS_BOSS_INTRO` | `mus_boss_intro.ogg` | 张角登场 / 血条出现前奏 | 16.00s（8 小节，120 BPM） | 否 |
| `MUS_BOSS_P1_BASE` | `mus_boss_p1_base.ogg` | Boss P1 基础 stem | 64.00s（32 小节，120 BPM） | 是，整文件循环 |
| `MUS_BOSS_P2_LAYER` | `mus_boss_p2_layer.ogg` | Boss P2 叠加 stem | 64.00s（32 小节，120 BPM） | 是，与 P1 同帧起播 |

- **无 `mus_boss_p3_*`**：D29/D01 明确不做 P3。
- 探索方案 A 锁死为 1 条主题 + 3 个 mix；不新增第 4 条探索曲、不新增独立 combat 资产。战斗强度用 `Music` 总线临时 +1.5 dB（精英 +2.0 dB）表达，脱战 250ms 回落。
- 风格方向仍是占位参考：民乐/堂鼓/低音弦 + 合成低频；**不在 Demo 前锁最终曲风、旋律或配器**。

### 1.2 SFX 30 个

| 类别 | 数量 | 资产 ID |
|---|---:|---|
| 玩家/能力 | 8 | `SFX_PL_LIGHT`、`SFX_PL_HEAVY`、`SFX_PL_HIT`、`SFX_PL_DEATH`、`SFX_PL_JUMP`、`SFX_PL_LAND`、`SFX_PL_FLIP_ON`、`SFX_PL_FLIP_STOMP` |
| 助战 | 4 | `SFX_AS_CALL`、`SFX_AS_LIUBEI`、`SFX_AS_GUANYU`、`SFX_AS_ZHANGFEI` |
| 小怪/精英 | 8 | `SFX_EN_SOLDIER_ALERT`、`SFX_EN_SOLDIER_SLASH`、`SFX_EN_SOLDIER_HIT`、`SFX_EN_ARCHER_SHOOT`、`SFX_EN_ARROW_FLY`、`SFX_EN_SHAMAN_CAST`、`SFX_EL_BRUTE_WINDUP`、`SFX_EL_BRUTE_SLAM` |
| Boss | 8 | `SFX_BS_THUNDER_WARN`、`SFX_BS_THUNDER_STRIKE`、`SFX_BS_SWORD`、`SFX_BS_SHOCK_CHARGE`、`SFX_BS_SHOCK_RELEASE`、`SFX_BS_PHASE_P2`、`SFX_BS_BREAK`、`SFX_BS_DEATH` |
| UI | 2 | `SFX_UI_TAP`、`SFX_UI_REWARD` |

- SFX 全部为 WAV PCM 44.1kHz/16-bit/单声道占位；战斗峰值 -6 dBFS、UI -12 dBFS，`SFX_BS_PHASE_P2` 峰值 -3 dBFS。
- 事件级变体与复用规则见 `cue_sheet_ch1_v0.1.csv`；资产路径/时长/峰值见 `placeholder_assets_v0.1.csv`。两份清单在 v0.2 中**内容不变**，仍为 38 项。
- 无 VO 资产、无 P3 资产、无 Ambience 资产；`Ambience` 仅保留总线与后续接口。

---

## 2. 锁定的 BGM/音频总线映射

### 2.1 五条总线

建议静态 `default_bus_layout.tres` 固定以下顺序；实现时按名称 `AudioServer.get_bus_index("Music")` 取索引，不硬编码数字。

| 顺序 | 总线 | Send 目标 | 音量控制 | 效果 / 用途 |
|---:|---|---|---|---|
| 0 | `Master` | — | 固定 0 dB，无主音量滑杆 | 最终输出；Limiter/HardLimiter ceiling -1 dBTP |
| 1 | `Music` | `Master` | 04 音乐滑杆（0–100 → 曲线） | BGM、stinger、Boss P1/P2 stems；Compressor 2:1 / -18 dBFS / 30ms / 250ms；LowPass 1200Hz 旁路待命 |
| 2 | `SFX` | `Master` | 04 音效滑杆（0–100 → 曲线） | 战斗/敌人/助战 SFX；Compressor 3:1 / -14 dBFS / 3ms / 60ms；16 路 player pool |
| 3 | `UI` | `SFX` | **无独立滑杆，跟随 SFX** | UI 音效；bus 自身 0 dB；4 路 player pool |
| 4 | `Ambience` | `SFX` | **无独立滑杆，跟随 SFX** | 预留；v0.2 无资产，后续环境声沿用此路由 |

### 2.2 路由规则

- `UI` 与 `Ambience` 的 **send 目标 = `SFX`**；`SFX` bus 音量曲线与效果器会作用到它们，因此 04 只保留音乐/音效两个 0–100 滑杆，不增第三/第四条曲线。
- `UI` / `Ambience` 自身 bus 音量固定 `0 dB`；其素材响度差异由资产目标解决（UI 峰值 -12 dBFS；Ambience 后续按 -24 LUFS 目标）。
- `Master` 固定 `0 dB`；v0.2 无主音量滑杆。
- `Music` 总线的战斗 lift/duck 与 04 音乐滑杆分层合成：`bus_db = curve(slider) + combat_lift_db - duck_db`。维护 `music_base_db`，避免重复叠加漂移。
- `cue_sheet_ch1_v0.1.csv` 的 `volume_db` 是相对资产归一化电平的偏移（0 dB = 资产目标响度），不是 04 滑杆值。

---

## 3. 锁定的 0–100 → dB 曲线

对 04 传来的整数 `p ∈ [0, 100]`：

```text
p = 0:      AudioServer.set_bus_mute(bus, true)       # 静音；volume_db 可保持 -80
p = 1..100: AudioServer.set_bus_mute(bus, false)
            gain = pow(p / 100.0, 1.5)
            volume_db = linear_to_db(gain)
                      = 30.0 * log10(p / 100.0)
            AudioServer.set_bus_volume_db(bus, volume_db)
```

- `Music` 滑杆只作用于 `Music`；`SFX` 滑杆只作用于 `SFX`，`UI`/`Ambience` 通过 send 自动跟随。
- 曲线为 γ=1.5 幂曲线，不是线性 dB，也不是线性幅度。

| p（%） | gain | dB | 说明 |
|---:|---:|---:|---|
| 0 | 0 | 静音 | `set_bus_mute(true)` |
| 1 | 0.001 | -60.0 | 最低可听档 |
| 10 | 0.0316 | -30.0 | 很轻 |
| 25 | 0.125 | -18.1 | 轻 |
| 50 | 0.3536 | -9.0 | 中等 |
| 70 | 0.5857 | -4.6 | 音乐首轮默认建议 |
| 80 | 0.7155 | -2.9 | 音效首轮默认建议 |
| 90 | 0.8538 | -1.4 | 接近满 |
| 100 | 1.000 | 0 | 满档，不放大 |

- 选型理由：线性 dB 在 50% 处 -40 dB，手机扬声器几乎不可闻；线性幅度低段变化过快；γ=1.5 保留中段可调范围，同时让 70/80 默认值接近满档。
- 默认首轮值音乐 70 / 音效 80；04 显示百分比，不显示 dB。若后续实测需调默认，只改默认百分比，不改公式；改公式须开新版本并记录 old→new。

---

## 4. Boss P1/P2 与关键 Cue 时序

### 4.1 Boss 两层 stem（无 P3）

| 阶段/事件 | 条件 | 音频动作 |
|---|---|---|
| 登场 | Boss 血条出现 | `MUS_BOSS_INTRO` 8 小节非循环 → `MUS_BOSS_P1_BASE` |
| P1 | 600→420 HP | `MUS_BOSS_P1_BASE` 整文件循环；`MUS_BOSS_P2_LAYER` 同帧起播但 `volume_db=-80` |
| 待切 P2 | HP≤420（招式进行中） | **只置 `pending_p2=true`**；不播音、不换层、不打断当前招式 |
| 切 P2 | `boss_action_finished`（状态机退出/硬直恢复结束）且 HP>0 | 立即 `SFX_BS_PHASE_P2` stinger；`MUS_BOSS_P2_LAYER` 0.25s 淡入到 0 dB；P1 base 不重启，可选 0.25s 降 1.5 dB |
| P2 | 420→0 HP | P1 base + P2 layer 持续；**无 P3 层、无 P3 二连冲击波/1.3x/气口音频** |
| 破防 | 倒转踩头成功 | 音乐 duck -4 dB / 0.5s + `SFX_BS_BREAK`；不停止音乐 |
| P2 归零 | HP≤0 | 取消 pending；停止/0.3s 淡出 base+P2；`SFX_BS_DEATH`；进入 1 键补刀收尾 |
| 最后一击 | 玩家 1 键补刀 | 叠 `SFX_BS_BREAK` + `SFX_BS_DEATH`（100ms 错位）；随后进入章末；**不扩 P3** |
| 重试/重置 | 祭坛门外复活重进 | `pending_p2=false`；`phase=1`；P2 layer 回 -80；重播 intro/base |

若同一招内 HP 从 >420 直接到 0：`boss_died` 优先，**不播 P2 stinger**。

### 4.1.1 “当前招式结束”音频定义（X2-03 澄清）

- **判定点**：Boss 招式状态机退出 / 硬直恢复（recovery）结束；不是预警结束，也不是伤害数字播完。具体信号/帧由 02/03 冻结。
- **残留弹道**：不单独延迟 P1→P2 音频切换。HP≤420 已置 `pending_p2` 时，当前招式进入状态机退出/恢复结束即触发 `boss_action_finished`；残留弹道继续由玩法层处理，不阻塞 stinger/淡入。若 02/03 后续另定“残留弹道也阻塞切换”，再按新口径改本规格。
- **hitstop / 暂停**：是否暂停 recovery 计时尚未最终签字，标**待 partner（03/02）确认**。音频层不自行判定 hitstop/暂停，只消费 `boss_action_finished`；若 partner 确认 hitstop/暂停顺延 recovery，则信号顺延，音频不额外加延迟、不改变 0.25s 参数。
- **保留 0.25s 交叉淡化/stinger**：`boss_action_finished` 且 HP>0 时，立即播放 `SFX_BS_PHASE_P2`（峰值 0–0.25s），`MUS_BOSS_P2_LAYER` 0.25s 从 -80→0 dB 淡入；P1 base 不重启、不打断当前招式。
- **失败回退**：R-021 保留；若实测 stinger 延迟/错位，回退到 HP≤420 立即切换 + 0.25s 淡入（允许打断当前招式）。

### 4.2 探索/章末 Cue 摘要

| Cue | 触发 | 音频动作 |
|---|---|---|
| B00 | 章标题 / IL-1-01 | `MUS_CH1_INTRO` → `MUS_CH1_VILLAGE` |
| B01 | 1-1 A1 | `MUS_CH1_VILLAGE` 整文件循环 |
| B02 | 1-1 A2 首敌仇恨 | `Music` 总线 +1.5 dB（250ms），不换曲、不加层 |
| B04 | 1-1 收尾 CG | duck -8 dB；切点停止 |
| B05 | 1-2 场景加载 | `MUS_CH1_CAMP`；常驻 AudioManager 时 1 小节等功率交叉淡化，否则 0.5s 出/入 |
| B07 | 1-2 能力解锁 | duck -6 dB；`SFX_UI_TAP` + `SFX_PL_FLIP_ON`；1.5s 恢复 |
| B08 | 1-3 场景加载 | `MUS_CH1_NIGHT` |
| B10 | C2 城门前补给 | `Music` -3 dB；启用低通 1200 Hz；离开旁路 |
| B11 | Boss 门 | 探索曲 1s 淡出 → 1.5s 静音 |
| B16 | 章末 / IL-1-05 | `MUS_CH1_END` 16 小节；2s 淡出 |
| B17 | 暂停 / 失焦 | 暂停：低通 800 Hz / -6 dB；失焦：0.5s 淡出；恢复 150ms |

完整 16 条 BGM cue + 37 条 SFX cue 见 `cue_sheet_ch1_v0.1.csv`（v0.2 不改事件映射）。**无配音 cue。**

---

## 5. Godot API 纸面契约与 03 待确认

> 按 D31，demo 只用 Godot `AudioServer`/`AudioStreamPlayer`。以下为纸面契约；X-11 的版本/API 假设仍由 03 或 partner 回复后定实现，本轮不写代码。

API 逐项清单沿用 `godot_api_checklist_v0.1.1.csv`（`G-01`–`G-16`，v0.2 不改契约）。03 需优先确认：

1. **G-01**：Godot 具体版本与 Android 导出模板。
2. **G-02/G-03**：静态 `default_bus_layout.tres` 是否可用；`AudioServer.get_bus_index`、`set_bus_volume_db`、`set_bus_mute`、`set_bus_send` 的参数顺序；`UI`/`Ambience` send = `SFX` 的写法与 autoload 初始化顺序。
3. **G-04/G-05/G-06**：`AudioStreamPlayer.finished` 对 OGG 是否可靠；`seek`/`get_playback_position` 精度；`AudioStreamOggVorbis.loop` 整文件循环是否 gapless；WAV `loop_begin/end` 单位。
4. **G-07/G-08/G-09**：`AudioEffectCompressor.sidechain`、`AudioEffectLowPassFilter` bypass、`AudioEffectLimiter`/`AudioEffectHardLimiter` 的版本类名与属性。
5. **G-10**：`get_time_to_next_mix` / `get_output_latency` 是否可用于 Boss 双 stem 同帧与延迟诊断。
6. **G-14/G-15**：autoload 暂停/失焦 `process_mode`；OGG 是否整段解码及双 stem 内存估算。

关键实现契约（不因 API 名字变化而变）：

- 5 条总线固定顺序与 send：`Music→Master`、`SFX→Master`、`UI→SFX`、`Ambience→SFX`；按名取索引，不硬编码索引。
- 0–100 曲线固定为 `30×log10(p/100)`（p>0），p=0 静音；两侧使用同一公式。
- 探索使用双 `AudioStreamPlayer` 交叉淡化；Boss 使用 `boss_base` + `boss_p2` 两个同帧循环 player，P2 只改 `volume_db`，不重启 base。
- 同资产 SFX ≤3 并发、总 SFX 16；P0 不可丢。
- 非循环 intro/end 若 `finished` 不可靠，用 `stream.get_length()` + 计时器兜底。
- 不支持 `sidechain` 时用 Tween/内部计时器改 `AudioServer.set_bus_volume_db`，维护 `music_base_db`，不取消 duck 验收。

---

## 6. 响度 / 循环 / 预算（首轮值不变）

| 项 | 首轮值 | 说明 |
|---|---|---|
| BGM 单曲 | -20 LUFS-I，True Peak -3 dBTP；整 loop 测量 | 三 mix 相互差 ≤1 LU；P1/P2 叠加后峰值不超 -1 dBTP |
| 战斗 SFX | 峰值 -6 dBFS | 与 BGM 同播不被掩蔽 |
| UI SFX | 峰值 -12 dBFS | 不压过战斗预警 |
| Stinger | 峰值 -3 dBFS；0–0.25s 内有可闻瞬态 | 招式结束后可第一时间识别 |
| Music 总线 | Compressor 2:1 / -18 dBFS / 30ms / 250ms | 保留一定动态 |
| SFX 总线 | Compressor 3:1 / -14 dBFS / 3ms / 60ms | 连击不糊 |
| Master | Limiter ceiling -1 dBTP；典型游玩 -16 LUFS-I | 无爆音、无泵感 |
| Duck | SFX→Music -2.5 dB（60ms/120ms）；破防 -4 dB/0.5s | 无呼吸式忽大忽小 |
| 手机扬声器 | 单声道兼容；Music 高通 90Hz；P2 层保留 1–3kHz 木石/雷鸣瞬态 | 后续 2–4GB 实测确认 |
| 包体预算 | BGM 8 个 OGG ≤7 MB；SFX 30 个 WAV ≤3 MB；总包 ≤10 MB | 制作占位包后实测 |
| 运行时内存 | 目标 ≤16 MB，硬上限 ≤24 MB（2–4GB 机） | 03/06 后续实测；超限先降采样/单声道 P2 |

### 6.1 循环规则

- BGM 循环文件（village/camp/night、boss_p1_base、boss_p2_layer）均为**整文件循环**：loop 起止 = 文件首尾，不设中段 loop offset。
- `MUS_CH1_INTRO`、`MUS_BOSS_INTRO`、`MUS_CH1_END` 不循环。
- OGG 若因编码器延迟出现接缝：先重编码/关首尾静音；仍不行对该 loop 改 WAV/ADPCM 或由 03 在导入层处理。
- WAV 回退：`LOOP_FORWARD`，`loop_begin=0`，`loop_end=总帧数`；具体单位以 03 确认的 Godot 版本为准。
- 验收标准：每 scene 至少 10 次连续循环无爆音/断点；Boss 连续 3 次 P1→P2 切换无错位。**该实测在当前按 v0.2 §9 暂缓，首版 Demo 后执行。**

### 6.2 2–4GB Android 实测回填状态

- 回填表仍保留在 `第1章demo音频Cue-sheet与占位包规格-v0.1.md` §8，字段为：机型/系统/输出路径/场景/BGM LUFS-I/TP/循环切换/延迟/掉音爆音/内存增量/结论。
- 当前状态：**`FUTURE_BACKFILL_AFTER_FIRST_DEMO`（暂缓）**。依据 v0.2 §9 第 2 条，06 测试/机型/商店与 07 商业化等首版第 1 章 Demo 后再排；本轮不催设备、不设日期、不把模拟器当最终真机结论。
- D34 验收目标仍有效：设备环节恢复后，按 2–4GB Android 扬声器/耳机实测回填；不达标先降动态（Music 2:1→3:1、阈值 -18→-20 dBFS、duck -2.5→-4 dB、P2 层峰值降 1.5–2 dB、缩短 SFX 尾音），仍失败再升级 01/03/06 决定降采样/单声道 P2。

---

## 7. 回退触发条件

| 编号/条款 | 触发条件 | 回退动作 | 回退目标 | Owner |
|---|---|---|---|---|
| R-020 | 1-2/1-3 氛围太同，或试玩/评审明确反馈两个 mix 区分不足 | 冻结当前 3 mix 方案，按回退机制转方案 B | 方案 B：两条短 loop（具体资产由 05 触发后出） | 05 |
| R-021 | 招式结束→`SFX_BS_PHASE_P2` 可闻峰值 >100ms；或 P2 层与 base 相位差 >30ms/可闻错位；连续 3 次复现 | 冻结“等招式结束”切换，改立即切换 | HP≤420 立即 stinger + 0.25s 淡入（允许打断当前招式） | 05/03 |
| D34（设备环节恢复后） | 2–4GB Android 扬声器/耳机：循环接缝可闻、爆音/掉音、P2 不可辨、响度不达标或内存超 24MB | 先按 §6 降动态复测；仍失败升级 01/03/06 | 降动态后的保守混音；必要时降采样/单声道 P2 | 05/06 |
| 循环接缝 | 10 次 loop 中出现 ≥1 次可闻间隙/爆音 | 先重编码 OGG；仍失败改 WAV/ADPCM 或导入层 loop 处理 | 样本级循环 | 05/03 |
| D01/R-001 | 02/01 后续决定恢复 P3 或改 Boss 收尾 | 冻结本 v0.2，不自行扩 P3 | 由 01/02 裁决另开版本；本轮不扩配音/P3 | 01/02/05 |
| D31 | 03 引入 Unity AudioMixer/Wwise/FMOD，或 Godot 版本能力不足 | 冻结接入；不改用中间件假设 | 保持 Godot AudioServer；缺能力用 WAV loop/Tween 降级 | 05/03 |
| D33 | 提出配音/口型需求 | 按范围外处理，单独立预算 | v0.2 仍无配音 | 01/02/05 |

---

## 8. 当前状态与下一步（无硬日历）

| 项 | 状态 |
|---|---|
| 38 个占位音频文件 | **仅清单，未生成**；`PLACEHOLDER_PENDING`；等待制作人授权（T-10） |
| 总线映射/0–100 曲线 | 已锁定：`Master/Music/SFX/UI/Ambience`，`UI`/`Ambience` 跟随 `SFX`，γ=1.5 幂曲线 |
| 03 Godot API | 仍为纸面契约；等 03/partner 回复 `godot_api_checklist_v0.1.1.csv` G-01–G-16；不写实现 |
| “当前招式结束”定义 | 已按 X2-03 纸面明确：状态机退出/硬直恢复结束；残留弹道不单独延迟；hitstop/暂停是否顺延 recovery 待 partner（03/02）确认 |
| 06 真机/测试 | 按 v0.2 §9 暂缓到首版第 1 章 Demo 后；届时回填 2–4GB 扬声器/耳机数据 |
| 04 UI | 可按音频 v0.2 的总线映射与曲线继续纸面 UI；只保留音乐/音效两个 0–100 滑杆 |
| 最终作曲/风格 | 不在 Demo 前锁定；待首版第 1 章 Demo 完成后再依据实际结果锁风格和最终音频 |
| 硬日历 | 无；质量优先，不按日期砍内容 |

**下一步顺序（不附日期）**：

1. 03/partner 回复 Godot 版本与关键 API（G-01、G-02/G-03、G-04/G-05、G-07/G-08/G-09、G-10、G-14/G-15），把纸面契约转成可实施清单；不在回复前写代码。
2. 制作人决定是否授权制作 38 个占位音频文件；授权前保持清单状态，不生成音频二进制。
3. 04 按锁定总线/曲线完成设置项映射：音乐滑杆→`Music`、音效滑杆→`SFX`，`UI`/`Ambience` 跟随 `SFX`，无第三滑杆。
4. 首版第 1 章 Demo 完成后，再按 06 设备环节回填 2–4GB Android 数据、按实际结果锁最终风格；任何失败先冻结并按回退机制处理。

---

*本文件为 05-音频线程现行 v0.2 纸面规格；v0.1/v0.1.1 保留为历史版本。未生成/修改任何音频文件、正式代码或根目录文档。*
