# 第1章 demo 音频 Cue sheet / 占位包规格 v0.1

> [线程] 05-音频  
> [版本] v0.1（2026-12-15）  
> [v0.1.1 补充] 总线映射与 0–100→dB 曲线已锁定，见 `第1章demo音频总线与音量曲线补充-v0.1.1.md`  
> [历史状态] 本文件为 v0.1 历史规格；默认口径 v0.2 已生效，现行音频纸面规格见 `第1章demo音频纸面规格-v0.2.md`  
> [依据] `../../01-总控/默认口径-v0.1.md:57-64`（D29–D34）；`../../01-总控/回退机制.md:37-60`（R-020/R-021）；`../../01-总控/制作分工与协作铁律-v0.1.md:100-109`  
> [状态] 规格草案；不制作最终作曲；不创建/修改音频文件；不改正式代码和根目录文档  
> [引擎] Godot `AudioServer` / `AudioStreamPlayer`；不使用 Unity AudioMixer、Wwise、FMOD

---

## 0. 结论

| 口径 | v0.1 采用 | 对应条款 |
|---|---|---|
| Boss 音乐 | 只做 P1/P2 两层 stem；**不做 P3** | D29 |
| 探索 BGM | 方案 A：1 条探索主题 + 3 个 mix（village / camp / night） | D30 |
| 引擎 | Godot `AudioServer` / `AudioStreamPlayer` | D31 |
| Boss 切阶段 | HP≤420 且当前招式结束后，0.25s 交叉淡化/stinger；不打断当前招式 | D32 |
| 配音 | 无配音；张角台词只走文字/字幕 | D33 |
| 响度/循环 | 先采用本规格首轮值；2–4GB Android 扬声器/耳机实测回填 | D34 |

占位包共 **38 个占位音频文件**：BGM 8 个 + SFX 30 个。全部标记 `PLACEHOLDER_PENDING`，本轮只出规格与清单，不生成音频文件。

---

## 1. 资产目录与命名

```text
res://audio/placeholder/bgm/     # 8 个 OGG 占位
res://audio/placeholder/sfx/     # 30 个 WAV 占位
03-制作规格/05-音频/cue_sheet_ch1_v0.1.csv             # 事件映射
03-制作规格/05-音频/placeholder_assets_v0.1.csv      # 资产清单
```

命名：BGM 用 `mus_`，音效用 `sfx_`；全部 lower_snake；文件名不带版本号，版本只记在清单里。最终曲替换占位文件时保持同名。

---

## 2. BGM 占位资产（8 个）

| 资产 ID | 文件名 | 用途 | 目标时长 | 循环 |
|---|---|---|---:|---|
| `MUS_CH1_INTRO` | `mus_ch1_intro.ogg` | 章标题 / IL-1-01 前奏 | 20.87s（8 小节） | 否 |
| `MUS_CH1_VILLAGE` | `mus_ch1_village.ogg` | 1-1 桃园村 mix | 83.48s（32 小节） | 是，整文件循环 |
| `MUS_CH1_CAMP` | `mus_ch1_camp.ogg` | 1-2 黄巾营寨 mix | 83.48s（32 小节） | 是，整文件循环 |
| `MUS_CH1_NIGHT` | `mus_ch1_night.ogg` | 1-3 巨鹿城道 mix | 83.48s（32 小节） | 是，整文件循环 |
| `MUS_CH1_END` | `mus_ch1_end.ogg` | 章末 / IL-1-05 收束 | 41.74s（16 小节） | 否 |
| `MUS_BOSS_INTRO` | `mus_boss_intro.ogg` | 张角登场 / 血条出现前奏 | 16.00s（8 小节） | 否 |
| `MUS_BOSS_P1_BASE` | `mus_boss_p1_base.ogg` | Boss P1 基础 stem | 64.00s（32 小节） | 是，整文件循环 |
| `MUS_BOSS_P2_LAYER` | `mus_boss_p2_layer.ogg` | Boss P2 叠加 stem | 64.00s（32 小节） | 是，与 P1 同帧起播 |
| — | — | **无 `mus_boss_p3_*`** | — | D29 明确不做 P3 |

风格占位方向：探索主题用古筝/竹笛/箫/堂鼓/低音弦 + 合成低频；村庄明亮、营寨压迫、夜路空冷。Boss 用祭祀堂鼓 + 低音铜管 + 失真古筝 + 合成低频；P2 层增加雷鸣鼓组与中高频木石打击，保证手机扬声器也能听出阶段变化。**无歌词、无人声、无配音。**

### 2.1 探索方案 A 的 3 个 mix

- 方案 A 锁死为 **1 条主题 + 3 个 mix**，不新增第 4 条探索曲、不新增独立 combat 资产。
- 战斗强度用引擎内动态混音表达：`Music` 总线临时 +1.5 dB（精英 +2.0 dB），脱战 250ms 回落；不换曲。
- 1-2/1-3 若被判定“氛围太同”，按 R-020 回退方案 B 两条短 loop，不在本版擅自加曲。

### 2.2 Boss 两层 stem

| 阶段 | 触发 | 播放 |
|---|---|---|
| P1 | `MUS_BOSS_INTRO` 结束后 | `MUS_BOSS_P1_BASE` 循环；`MUS_BOSS_P2_LAYER` 同帧起播但 `volume_db=-80` |
| P2 | HP≤420 且当前招式结束 | `SFX_BS_PHASE_P2` stinger + `MUS_BOSS_P2_LAYER` 0.25s 淡入到 0 dB；P1 base 不重启，可选 0.25s 降 1.5 dB |
| 破防 | 倒转踩头成功 | 音乐 duck -4 dB / 0.5s + `SFX_BS_BREAK`，不停止音乐 |
| 死亡 | HP≤0 | 取消待切 P2，停止 base/P2，0.3s 内收尾 + `SFX_BS_DEATH` |

**硬规则：HP≤420 只置 `pending_p2=true`，不立刻切音；必须等 Boss 当前招式结束信号。**

---

## 3. 事件 Cue sheet（摘要）

完整机器可读版见 `cue_sheet_ch1_v0.1.csv`。CSV 中 `volume_db` 是相对归一化资产的增益偏移（0 dB = 资产目标响度），`fade_ms` 是过渡时长，`loop=true` 表示整文件循环。核心事件如下：

| Cue | 场景 / 触发 | 动作 | 参数 |
|---|---|---|---|
| B00 | 章标题 / IL-1-01 | `MUS_CH1_INTRO` → `MUS_CH1_VILLAGE` | 92 BPM；前奏非循环；村庄 2s 淡入 |
| B01 | 1-1 A1 教学 | `MUS_CH1_VILLAGE` | 32 小节整文件循环 |
| B02 | 1-1 A2 首敌仇恨 | `Music` 总线 +1.5 dB | 250ms；不换曲、不加层 |
| B03 | 1-1 脱战 3s | `Music` 总线回 0 dB | 250ms |
| B04 | 1-1 收尾 CG | duck -8 dB；CG 切点停止 | 0.5s duck；不拖尾 |
| B05 | 1-2 加载 | `MUS_CH1_CAMP` | 1 小节等功率交叉淡化；若场景加载阻塞则 0.5s 出/0.5s 入 |
| B06 | B2 黄巾力士刷新 | `Music` 总线 +2.0 dB | 250ms；用 SFX 强调 |
| B07 | 1-2 能力解锁 | duck -6 dB；`SFX_UI_TAP` + `SFX_PL_FLIP_ON` | 1.5s 后恢复 |
| B08 | 1-3 加载 | `MUS_CH1_NIGHT` | 同 B05 |
| B09 | C1 混编战斗 | `Music` 总线 +1.5 dB | 250ms |
| B10 | C2 城门前补给 | `Music` 总线 -3 dB；启用低通 1200 Hz | 1 小节过渡；离开 C2 旁路低通 |
| B11 | Boss 门 | 探索曲 1s 淡出 → 1.5s 静音 | 给登场雷击留空间 |
| B12 | Boss 血条出现 | `MUS_BOSS_INTRO` → `MUS_BOSS_P1_BASE` | 120 BPM；8 小节前奏非循环 |
| B13 | HP≤420 | **只记 pending，不播切阶段音** | 等 `boss_action_finished` |
| B14 | 招式结束且 HP>0 | `SFX_BS_PHASE_P2` + P2 层 0.25s 淡入 | stinger 峰值落在 0–0.25s；总尾部≤1.2s |
| B15 | 0% / 最后一击 | 取消 pending；停止 stem；`SFX_BS_DEATH` | 0.3s 收尾；1.5s 静音 |
| B16 | 章末 / IL-1-05 | `MUS_CH1_END` | 16 小节；2s 淡出 |
| B17 | 暂停 / 失焦 | `Music` 低通 800 Hz / -6 dB；失焦 0.5s 淡出 | 恢复 150ms |

---

## 4. SFX 占位资产（30 个）

格式：WAV PCM，44.1kHz / 16-bit / 单声道；峰值先按战斗 -6 dBFS、UI -12 dBFS。全部为占位目标时长，不是最终音色验收。

| 资产 ID | 文件 | 绑定事件 | 目标上限 | 复用 / 变体 |
|---|---|---|---:|---|
| `SFX_PL_LIGHT` | `pl_light.wav` | 轻击 1–3 段 | 0.18s | 3 次播放用 pitch 0.94/1.0/1.06 |
| `SFX_PL_HEAVY` | `pl_heavy.wav` | 4 连段终结 / 重击 | 0.35s | 与 light 第 4 击切换 |
| `SFX_PL_HIT` | `pl_hit.wav` | 主角受击 | 0.25s | — |
| `SFX_PL_DEATH` | `pl_death.wav` | 主角死亡 | 0.80s | — |
| `SFX_PL_JUMP` | `pl_jump.wav` | 跳跃 | 0.15s | 起点用 |
| `SFX_PL_LAND` | `pl_land.wav` | 落地 | 0.18s | pitch 稍低可复用于重物落地 |
| `SFX_PL_FLIP_ON` | `pl_flip_on.wav` | 天地倒转发动 | 0.35s | 布料层可叠经幡 |
| `SFX_PL_FLIP_STOMP` | `pl_flip_stomp.wav` | 倒转踩击 | 0.25s | 踩敌/破防底音 |
| `SFX_AS_CALL` | `as_call.wav` | 助战入场通用 | 0.40s | 三名助战共用 |
| `SFX_AS_LIUBEI` | `as_liubei.wav` | 昭烈护盾 / 回血 | 0.80s | — |
| `SFX_AS_GUANYU` | `as_guanyu.wav` | 青龙斩 | 0.70s | — |
| `SFX_AS_ZHANGFEI` | `as_zhangfei.wav` | 喝断当阳 | 0.90s | — |
| `SFX_EN_SOLDIER_ALERT` | `en_soldier_alert.wav` | 散兵发现玩家 / 召唤出现 | 0.30s | Boss 召唤 2 散兵错位 80ms |
| `SFX_EN_SOLDIER_SLASH` | `en_soldier_slash.wav` | 散兵单刀挥砍 | 0.28s | pitch 0.95–1.05 |
| `SFX_EN_SOLDIER_HIT` | `en_soldier_hit.wav` | 散兵受击 / 死亡 | 0.35s | 死亡 pitch 0.80 + 低频层 |
| `SFX_EN_ARCHER_SHOOT` | `en_archer_shoot.wav` | 弓手放箭 | 0.35s | — |
| `SFX_EN_ARROW_FLY` | `en_arrow_fly.wav` | 箭飞行 / 被踩掉 | 0.50s | 被踩掉时短淡出 |
| `SFX_EN_SHAMAN_CAST` | `en_shaman_cast.wav` | 妖术师符咒球 / 加攻 buff / 瞬移 | 0.60s | buff pitch +2；瞬移 pitch +5 + 100ms 淡出 |
| `SFX_EL_BRUTE_WINDUP` | `el_brute_windup.wav` | 力士冲撞 0.8s 预警 | 0.80s | 与红条同步 |
| `SFX_EL_BRUTE_SLAM` | `el_brute_slam.wav` | 震地 / 冲撞命中 / 硬直 / 死亡 | 0.70s | pitch 与低频层区分，经幡木质层复用 |
| `SFX_BS_THUNDER_WARN` | `bs_thunder_warn.wav` | 三雷落点预警 / 召唤前摇 | 0.80s | 三雷可叠 3 次 |
| `SFX_BS_THUNDER_STRIKE` | `bs_thunder_strike.wav` | 雷击 / 开场落石 | 0.70s | 三雷逐次 pitch +1st |
| `SFX_BS_SWORD` | `bs_sword.wav` | 符剑三连斩 | 0.35s | 0 / 0.28 / 0.56s 三次，pitch 0.96/1.0/1.04 |
| `SFX_BS_SHOCK_CHARGE` | `bs_shock_charge.wav` | 地面冲击波蓄力 / 红圈 | 1.00s | 与红圈、天花板提示同步 |
| `SFX_BS_SHOCK_RELEASE` | `bs_shock_release.wav` | 冲击波释放 | 0.80s | — |
| `SFX_BS_PHASE_P2` | `bs_phase_p2.wav` | P1→P2 阶段 stinger | 1.20s | 仅 P2 版；峰值 0–0.25s |
| `SFX_BS_BREAK` | `bs_break.wav` | 倒转踩头破防 / 血条金闪 | 0.60s | 叠 `SFX_PL_FLIP_STOMP` 低频 |
| `SFX_BS_DEATH` | `bs_death.wav` | 张角跪地 / 最后一击 | 1.80s | 最后补刀叠 `SFX_BS_BREAK` |
| `SFX_UI_TAP` | `ui_tap.wav` | 点击 / 确认 / 返回 / 教学 / 血条刻度 | 0.12s | pitch 0.90–1.12 区分语义 |
| `SFX_UI_REWARD` | `ui_reward.wav` | 结算 / 拾取 / 回血 / 好感提示 | 0.50s | pitch 0.96/1.0/1.04 |

优先级：P0 为玩家攻击/受击/倒转/踩击、Boss 预警/雷击/冲击波/阶段/破防、精英预警、UI 确认；P1 为跳跃/落地、拾取/好感、经幡、Boss 死亡尾音。

---

## 5. Godot 接入规格

> 按 Godot 4.x 的 `AudioServer` / `AudioStreamPlayer` 能力编写；具体版本和属性名由 03 确认。若属性名随版本不同，只换实现名，不改变本规格的时序和数值。

### 5.1 音频总线

| 总线 | Send | 效果 / 默认值 | 用途 |
|---|---|---|---|
| `Master` | — | Limiter/HardLimiter ceiling -1 dBTP | 总输出 |
| `Music` | `Master` | Compressor 2:1，阈值 -18 dBFS，attack 30ms，release 250ms；LowPass 1200Hz 旁路待命 | BGM、stinger、Boss stems |
| `SFX` | `Master` | Compressor 3:1，阈值 -14 dBFS，attack 3ms，release 60ms；16 路 player pool | 战斗/敌人/助战 SFX |
| `UI` | `SFX` | 0 dB；4 路 player pool；无独立滑杆，跟随 SFX | UI 音效 |
| `Ambience` | `SFX` | 0 dB；无独立滑杆，跟随 SFX；v0.1 无资产 | 后续环境声 |

- 04 设置映射（v0.1.1 锁定）：音乐滑杆 → `Music`；音效滑杆 → `SFX`；`UI`/`Ambience` 通过 send 跟随 `SFX`，不增第三滑杆；0–100→dB 曲线见 v0.1.1 补充。默认首轮值音乐 70 / 音效 80。
- 战斗强度：不新增资产，用 `AudioServer.set_bus_volume_db(music_bus, base_db + 1.5)`；精英 +2.0 dB；脱战 250ms 回 `base_db`。
- C2 低谷：对 `Music` 启用 `AudioEffectLowPassFilter`（cutoff 1200Hz）并 -3 dB；离开 C2 旁路低通并回 0 dB。
- Duck：优先 `AudioEffectCompressor.sidechain`（若版本支持）；不支持则用 Tween 改 `AudioServer.set_bus_volume_db`，维护 `music_base_db` 防止音量叠加漂移。SFX→Music duck -2.5 dB，attack 60ms / release 120ms；破防 duck -4 dB / 0.5s。

### 5.2 Player 结构

| Player | 总线 | 说明 |
|---|---|---|
| `bgm_a` / `bgm_b` | `Music` | 探索曲双 player，用于跨场景 1 小节等功率交叉淡化 |
| `boss_base` | `Music` | `MUS_BOSS_P1_BASE`，整文件循环，P1 起播 |
| `boss_p2` | `Music` | `MUS_BOSS_P2_LAYER`，与 base 同帧起播；初始 `volume_db=-80`，循环 |
| `stinger_player` | `Music` | 一次性播放 `SFX_BS_PHASE_P2` |
| `sfx_pool[16]` | `SFX` | 复用池；同资产最多 3 并发，P0 可抢占 P1/P2 最旧实例 |
| `ui_pool[4]` | `UI` | UI 音效池；不抢占战斗 SFX |

### 5.3 循环与交叉淡化

- **探索 mix**：92 BPM、4/4、32 小节整文件循环。loop 起止 = 文件首尾；不设中段 loop offset。跨场景优先 1 小节（2.6087s）等功率交叉淡化；若 03 确认场景加载会阻塞音频，则退化为 0.5s 淡出 + 0.5s 淡入。
- **Boss stems**：120 BPM、4/4、32 小节，两条 stem 等长、同帧 `play()`；起播或每次过门后校验 `get_playback_position()`，差值 >30ms 时在非关键拍对齐。阶段切换不重启 base。
- **P2 切换**：`SFX_BS_PHASE_P2` 立即 `play()`；`boss_p2.volume_db` 从 -80 用 Tween 在 0.25s 内到 0 dB（如需，base 同步 0.25s 降 1.5 dB）。
- **S 小段/intro/end**：`MUS_CH1_INTRO`、`MUS_BOSS_INTRO`、`MUS_CH1_END` 不循环，分别接村庄 loop、P1 base、章末淡出。
- **OGG 导入**：`AudioStreamOggVorbis.loop = true`（loop 文件）；无论引擎是否自带 loop marker，均按**整文件循环**验收，导出时关闭首尾静音。OGG 编码延迟若造成接缝，先重编码；仍不行则对该 loop 改 WAV/ADPCM 或由 03 在导入层处理，不退回合成立体声大文件。
- **WAV 回退**：`AudioStreamWAV.loop_mode = LOOP_FORWARD`，`loop_begin=0`，`loop_end=总帧数`；不写中段循环点。

### 5.4 HP≤420 阶段切换时序（D32）

```text
boss_hp_changed(hp):
  if phase == 1 and hp > 0 and hp <= 420:
    pending_p2 = true          # 不播音、不换层、不打断招式

boss_action_finished(action_id):  # 招式硬直/恢复结束信号，由 03/02 定义
  if pending_p2 and hp > 0:
    pending_p2 = false
    phase = 2
    stinger_player.play(SFX_BS_PHASE_P2)   # 立即
    tween boss_p2.volume_db: -80 -> 0 dB over 0.25s
    optional: tween base.volume_db -1.5 dB over 0.25s

boss_died:
  pending_p2 = false
  stop/fade boss_base + boss_p2 over 0.3s
  play SFX_BS_DEATH

boss_reset:
  pending_p2 = false; phase = 1
  boss_p2.volume_db = -80
  restart boss_base + boss_p2
```

- 若同一招内 HP 从 >420 直接到 0：`boss_died` 优先，**不播 P2 stinger**。
- 若 HP 在招式中间跌破 420：保持 P1 音乐到当前招式结束；期间不提示、不预亮 P2。
- “当前招式结束”指招式状态机退出/硬直恢复结束，不是预警结束，也不是伤害数字播完；具体帧由 02/03 冻结。
- stinger 峰值落在触发后 0–0.25s；P2 层淡入 0.25s；不改变 BPM/调性，不重启 P1。

### 5.5 其他

- **暂停/失焦**：暂停时 `Music` 低通 800Hz / -6 dB；失焦 0.5s 淡出，恢复 150ms 淡入。SFX 不跨暂停续播。
- **延迟**：SFX 触发到进入混音 ≤50ms（不含设备输出延迟）；stinger 在 `boss_action_finished` 同帧触发。
- **并发**：同 SFX 最多 3 个实例，总 SFX 16 个；`boss_phase_p2`、`boss_death`、`player_hit`、`el_brute_windup` 为 P0 不可丢。
- **跨场景**：建议 03 用常驻 autoload `AudioManager` 保持 BGM 与 bus 状态；场景只发事件，不直接持有 BGM player。若不用 autoload，则每次场景加载 0.5s 出/入，不假装跨场景无缝。
- **无配音**：不建 VO player、不做口型/字幕音频同步；张角台词由 02/04 走文字/字幕。

---

## 6. 占位方案

| 项 | 占位交付 | 替换规则 |
|---|---|---|
| 探索 BGM | 3 个 32 小节 mix（village/camp/night）+ 1 前奏 + 1 章末 | 同 BPM/调性/小节网格；最终曲同名替换，不改事件 |
| Boss BGM | `mus_boss_p1_base` + `mus_boss_p2_layer` 两条等长 stem + intro | 两层同长、同起播点；P2 层只做叠加，不重写 P1 时间轴 |
| SFX | 30 个 WAV；foley + 合成器即可 | 同名替换；保持时长上限和峰值目标 |
| 接入包 | `cue_sheet_ch1_v0.1.csv` + `placeholder_assets_v0.1.csv` | 事件 ID 不变，改素材只改清单路径 |
| 许可 | 每个资产记录来源/许可（CC0/自制/已购） | 不用游戏/影视扒带；商用前复核授权 |

先交 `PLACEHOLDER_audio_v0.1` 的规格和清单；占位音频文件制作另开授权，不在本轮生成。接入顺序：1-1 → 1-2 → 1-3 → Boss。v0.2 已取消硬日历截止，不按日期砍内容。

---

## 7. 响度 / 压缩 / 循环 / 预算

| 项 | 首轮值（v0.1） | 验收 |
|---|---|---|
| BGM 单曲 | -20 LUFS-I，True Peak -3 dBTP；整 loop 测量 | 三 mix 相互响度差 ≤1 LU；P1/P2 stem 叠加后峰值不超 -1 dBTP |
| 战斗 SFX | 峰值 -6 dBFS；短音以 peak 计 | 与 BGM 同播不被掩蔽 |
| UI SFX | 峰值 -12 dBFS | 不压过战斗预警 |
| Stinger | 峰值 -3 dBFS；0–0.25s 内有可闻瞬态 | 招式结束后可第一时间识别 |
| Music 总线 | Compressor 2:1 / -18 dBFS / 30ms / 250ms | 不做硬削波；保留一小段动态 |
| SFX 总线 | Compressor 3:1 / -14 dBFS / 3ms / 60ms | 连击不糊 |
| Master | Limiter ceiling -1 dBTP；典型游玩 -16 LUFS-I | 无爆音、无泵感 |
| Duck | SFX→Music -2.5 dB（60ms/120ms）；破防 -4 dB/0.5s | 无呼吸式忽大忽小 |
| 手机扬声器 | 单声道兼容；Music 高通 90Hz；P2 层保留 1–3kHz 木石/雷鸣瞬态 | 2–4GB Android 扬声器可辨 P1/P2 |
| 包体预算 | BGM 8 个 OGG ≤7 MB；SFX 30 个 WAV ≤3 MB；音频总包 ≤10 MB | 构建后实测 |
| 运行时内存 | 目标 ≤16 MB，硬上限 ≤24 MB（2–4GB 机） | 03/06 实测；超限先降采样/单声道 P2，再评审 |

**D34 不达标处理**：先降动态，不先改作曲——Music 压缩 2:1→3:1、阈值 -18→-20 dBFS、duck -2.5→-4 dB、P2 层峰值降 1.5–2 dB、缩短 SFX 尾音；复测仍失败再降 OGG 质量/采样率，或由 01/03/06 决定范围回退。

---

## 8. 2–4GB Android 实测回填表（v0.2：首版 Demo 后由 06 实测回填，当前暂缓）

> 所有单元格当前为 `待实测`。测扬声器与耳机两条路径；每场景至少连续播放 10 次 loop，Boss 至少连续 3 次 P1→P2 切换。按 `01-总控/默认口径-v0.2.md` §9 第 2 条，06 测试/机型/商店当前暂缓，待首版第 1 章 Demo 后回填；本轮不催设备、不设日期。

| 设备档位 | 机型/系统 | 输出 | 场景 | BGM LUFS-I | TP dBTP | 循环/切换结果 | 切换延迟 ms | 掉音/爆音 | 内存增量 MB | 结论 |
|---|---|---|---|---|---|---|---|---|---|---|
| 2GB | 待定 | 扬声器 | 1-1 village | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 |
| 2GB | 待定 | 耳机 | Boss P1→P2 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 |
| 3GB | 待定 | 扬声器 | 1-2 camp + 力士 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 |
| 3GB | 待定 | 扬声器 | 1-3 night / C2 低通 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 |
| 4GB | 待定 | 耳机 | 1-1→1-2 跨场景 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 |
| 4GB | 待定 | 耳机 | Boss P1→P2 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 | 待实测 |

回填要求：记录实测 `LUFS-I`、True Peak、10 次循环接缝、`boss_action_finished`→stinger 可闻延迟、掉音/爆音次数、音频内存增量；任何 `失败` 先按回退机制冻结。

---

## 9. 回退触发条件

| 编号/条款 | 触发条件 | 回退动作 | 回退目标 | Owner |
|---|---|---|---|---|
| R-020 | 1-2/1-3 氛围太同，或试玩/评审明确反馈两个 mix 区分不足 | 冻结当前 3 mix 方案，按回退机制转方案 B | 方案 B：两条短 loop（具体资产由 05 在触发后出） | 05 |
| R-021 | 招式结束→`SFX_BS_PHASE_P2` 可闻峰值 >100ms；或 P2 层与 base 相位差 >30ms/可闻错位；连续 3 次复现 | 冻结“等招式结束”切换，改立即切换 | HP≤420 立即 stinger + 0.25s 淡入（允许打断当前招式） | 05/03 |
| D34 | 2–4GB Android 扬声器/耳机：循环接缝可闻、爆音/掉音、P2 不可辨、响度不达标或内存超 24MB | 先按第 7 节降动态并复测；仍失败再升级 01/03/06 | 降动态后的保守混音；必要时降采样/单声道 P2 | 05/06 |
| 循环接缝 | 10 次 loop 中出现 ≥1 次可闻间隙/爆音 | 先重编码 OGG；仍失败改 WAV/ADPCM 或导入层 loop 处理 | 样本级循环 | 05/03 |
| D01/R-001 | 02/01 决定恢复 P3 或改 Boss 收尾 | 冻结本 v0.1，不自行加 P3 音频 | 另开 v0.2 规格，增 P3 stem/事件 | 01/02/05 |
| D31 | 03 引入 Unity AudioMixer/Wwise/FMOD，或 Godot 版本能力不足 | 冻结接入；不改用中间件假设 | 保持 Godot AudioServer；缺能力用 WAV loop/Tween 降级 | 05/03 |
| D33 | 提出配音/口型需求 | 按范围外处理，单独立预算 | v0.1 仍无配音 | 01/02/05 |

---

## 10. 跨线程问题与待确认

- **03｜Godot 版本与接口**：确认 Godot 4.x 具体版本、`AudioStreamOggVorbis.loop`/`AudioStreamWAV.loop_mode` 行为、`AudioEffectLowPassFilter`/Limiter 类名、`volume_linear` 是否存在；确认 `boss_action_finished` 信号或等价状态。
- **03｜常驻 AudioManager**：确认用 autoload 保持跨场景 BGM，还是每场景重建；前者才能做 1 小节交叉淡化，后者按 0.5s 出/0.5s 入。
- **02/03｜招式结束定义**：明确“当前招式结束后”取硬直恢复结束还是状态机退出；P2 阈值 420 由 02 数值表确认。
- **04｜设置与 UI 事件**：音乐/音效滑杆映射到 `Music`/`SFX`（UI 跟随 SFX）；确认暂停/失焦、教学、Boss 血条刻度、结算/拾取/好感事件 ID。
- **06｜设备实测**：提供 2–4GB Android 机型矩阵，按第 8 节回填 LUFS/TP/接缝/延迟/内存。
- **01/02｜范围再确认**：D29 无 P3、D33 无配音保持有效；若 R-001 恢复 P3，按第 9 节开 v0.2。
- **02/04｜字幕**：张角台词只走文字/字幕；字幕排版与触发由 02/04 负责，05 不做 VO。
- **08｜最终风格**：本版只锁占位规格；最终作曲前仍需 3–5 首参考曲、授权确认和风格签收。

---

*本文件为 05-音频线程 v0.1 规格草案。未生成/修改任何音频文件、正式代码或根目录文档。*
