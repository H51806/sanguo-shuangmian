# 第1章 demo 音频总线与音量曲线补充 v0.1.1

> [线程] 05-音频  
> [版本] v0.1.1（2026-12-15）  
> [历史状态] 默认口径 v0.2 已生效；本补充已并入现行 `第1章demo音频纸面规格-v0.2.md`，保留为 v0.1 历史补充  
> [性质] 纸面补充；不替代 v0.1 Cue sheet/占位包规格，不生成音频文件，不改代码或根目录文档  
> [依据] `../../01-总控/第1章问题收集与下一步-2026-12-15.md:45`（T-10）、`:60`（X-06）、`:65`（X-11）、`:66`（X-12）、`:88`（§5 顺序 4）、`:98`（§6 第 3 条）  
> [关联] `第1章demo音频Cue-sheet与占位包规格-v0.1.md`、`cue_sheet_ch1_v0.1.csv`、`placeholder_assets_v0.1.csv`

---

## 0. 结论

v0.1.1 只锁定三件事：

1. **总线固定为 5 条**：`Master` / `Music` / `SFX` / `UI` / `Ambience`。
2. **UI 与 Ambience 跟随 SFX**：两条总线的 send 目标均为 `SFX`，不设独立滑杆，04 只保留音乐/音效两个滑杆。
3. **0–100 → dB 曲线固定**：`p=0` 静音；`p=1..100` 用 `dB = 30 × log10(p / 100)`（等价 `gain = (p/100)^1.5`，`linear_to_db`）。

38 个占位资产**仍只是清单**：BGM 8 + SFX 30，全部 `PLACEHOLDER_PENDING`；T-10 未关闭，是否制作音频由制作人授权。v0.1 的 Cue sheet、循环点、Boss P1/P2 时序、无配音、响度/回退条款均不变。

---

## 1. 锁定的总线映射

建议使用静态 `default_bus_layout.tres` 建 5 条总线，顺序固定如下；实现时按总线名 `AudioServer.get_bus_index("Music")` 取索引，不硬编码数字。

| 顺序 | 总线 | Send 目标 | 音量由谁控制 | 效果/用途 |
|---:|---|---|---|---|
| 0 | `Master` | — | 固定 0 dB，无主音量滑杆 | 最终输出；Limiter/HardLimiter ceiling -1 dBTP |
| 1 | `Music` | `Master` | 04 音乐滑杆（0–100 → 曲线） | BGM、stinger、Boss P1/P2 stems；Compressor 2:1 / -18 dBFS / 30ms / 250ms；LowPass 1200Hz 旁路待命 |
| 2 | `SFX` | `Master` | 04 音效滑杆（0–100 → 曲线） | 战斗/敌人/助战 SFX；Compressor 3:1 / -14 dBFS / 3ms / 60ms；16 路 player pool |
| 3 | `UI` | `SFX` | **无独立滑杆，跟随 SFX** | UI 音效；bus 自身 0 dB，4 路 player pool |
| 4 | `Ambience` | `SFX` | **无独立滑杆，跟随 SFX** | 预留；v0.1 无资产，后续环境声沿用此路由 |

### 1.1 路由规则

- `UI` 与 `Ambience` 的 **send 目标 = `SFX`**；`SFX` 的 bus 音量曲线与效果器会作用到它们，因此不需要在 04 设置里增加第三/第四个滑杆。
- `UI` / `Ambience` 自身 bus 音量固定 `0 dB`，不额外乘第二条曲线；其素材响度差异由资产目标峰值/LUFS 解决（UI 峰值 -12 dBFS，Ambience 后续按 -24 LUFS 目标）。
- `Master` 固定 `0 dB`；v0.1.1 没有主音量滑杆。若未来加主音量，另开版本，不在本版偷偷加第三条曲线。
- 04 设置只显示「音乐」与「音效」两个 0–100 百分比；`UI` / `Ambience` 跟随 `SFX` 滑杆。
- 总线不因场景切换重建；若 03 用 autoload `AudioManager`，启动时只初始化一次，避免效果器/连接被重置。

### 1.2 与 Cue 偏移的关系

- 资产本身按 v0.1 目标归一化（BGM -20 LUFS-I；SFX 峰值档位固定）。
- `cue_sheet_ch1_v0.1.csv` 里的 `volume_db` 是**相对资产归一化电平的偏移**（0 dB = 资产目标响度），不是 04 滑杆值。
- 运行时合成：`bus_db = curve(slider) + combat_lift_db - duck_db`。战斗 lift/破防 duck 先维护在 `music_base_db` 上，避免重复叠加漂移；`Music` 滑杆变化时重算 base，不覆盖当前 duck 状态。

---

## 2. 0–100 → dB 曲线（建议并锁定）

### 2.1 公式

对 04 传来的整数 `p ∈ [0, 100]`：

```text
p = 0:      AudioServer.set_bus_mute(bus, true)       # 静音；volume_db 可保持 -80
p = 1..100: AudioServer.set_bus_mute(bus, false)
            gain = pow(p / 100.0, 1.5)
            volume_db = linear_to_db(gain)
                      = 30.0 * log10(p / 100.0)          # 等价写法
            AudioServer.set_bus_volume_db(bus, volume_db)
```

- `Music` 滑杆只作用于 `Music` 总线。
- `SFX` 滑杆只作用于 `SFX` 总线；`UI`/`Ambience` 通过 send 自动跟随，不再单独调 dB。
- 曲线为 **γ = 1.5 的幂曲线**，不是线性 dB 滑杆，也不是线性幅度滑杆。

### 2.2 关键点

| p（%） | gain（线性） | dB | 说明 |
|---:|---:|---:|---|
| 0 | 0 | 静音 | `set_bus_mute(true)` |
| 1 | 0.001 | -60.0 dB | 最低可听档 |
| 5 | 0.0112 | -39.0 dB | 极轻 |
| 10 | 0.0316 | -30.0 dB | 很轻 |
| 25 | 0.125 | -18.1 dB | 轻 |
| 50 | 0.3536 | -9.0 dB | 中等 |
| 70 | 0.5857 | -4.6 dB | v0.1 音乐默认建议 |
| 80 | 0.7155 | -2.9 dB | v0.1 音效默认建议 |
| 90 | 0.8538 | -1.4 dB | 接近满 |
| 100 | 1.000 | 0 dB | 满档，不放大 |

### 2.3 选型理由

- 线性 dB 滑杆（0→-80、100→0）在 50% 处是 -40 dB，手机扬声器上中段几乎不可闻，不可用。
- 线性幅度滑杆（0→0、100→1）在低段变化过快，50% 只有 -6 dB，滑块前半段区分弱。
- `γ=1.5` 在 50% 为 -9 dB、70% 为 -4.6 dB、80% 为 -2.9 dB，既保留中段可调范围，也让 70/80 默认值接近满档；不需要在每个音量步进上做例外。
- 0 档明确静音；1 档 -60 dB，避免 `log10(0)`，也避免 1% 仍过响。

### 2.4 默认值与变更规则

- 首轮默认：音乐 70、音效 80（沿用 v0.1）；04 显示百分比，不显示 dB。
- 若 06 真机后认为默认偏小/偏大，只允许先改**默认百分比**，不改曲线公式；要改公式必须开 v0.2 并记录 old→new。
- 04 可缓存 0–100 的预计算表或滑动时即时计算；两条总线使用同一公式，不各写一套。

---

## 3. 需 03 确认的 Godot API 清单

> 以下全部是纸面契约，不代表已在本工作区验证。按 X-11，Godot 版本/路径/API 由 03 或 partner 回复后再定实现；未确认前不写实现。

| ID | Godot API / 能力 | 本规格用途 | 需 03 确认 | 不支持或行为不符时的降级 |
|---|---|---|---|---|
| G-01 | Godot 4.x 具体版本、Android 导出模板 | 所有音频 API 的基线 | 版本号、是否为 4.2/4.3/4.4+、目标 Android 最低版本 | 先按版本降级到 Godot 4.x 稳定子集；不引入 Wwise/FMOD |
| G-02 | `AudioServer.get_bus_index(name)`、`set_bus_volume_db`、`set_bus_mute`、`set_bus_send` | 5 条总线映射、0–100 曲线、UI/Ambience send 到 SFX | 方法签名/是否存在；`set_bus_send(audio_bus, send_to_bus)` 参数顺序 | 用静态 `default_bus_layout.tres` 配置总线，代码只改 volume/mute；send 在布局资源里固定 |
| G-03 | `AudioServer.add_bus` / 静态 `default_bus_layout.tres` / `AudioServer.get_bus_count` | 启动时 5 条总线只初始化一次 | autoload 初始化顺序；总线索引是否随资源重载变化 | 用静态布局，不运行时增删总线；按名取索引 |
| G-04 | `AudioStreamPlayer.play/stop/seek/get_playback_position`、`volume_db`、`bus`、`finished` | BGM 双 player、Boss 双 stem、non-loop intro/end 衔接 | `finished` 是否对 OGG 可靠触发；`seek` 精度；`get_playback_position` 单位/精度 | 非循环段落用 `stream.get_length()` + 计时器兜底；不对 OGG 做依赖精度的 seek |
| G-05 | `AudioStreamOggVorbis.loop`、`loop_offset` 与整文件循环 | 32 小节 BGM/stem 循环 | OGG 循环是否 gapless；编码器延迟是否造成接缝；文件是否整段解码进内存 | 重编码/裁切首尾静音；仍失败则对该 loop 改 WAV/ADPCM 或 03 在导入层处理 |
| G-06 | `AudioStreamWAV.loop_mode = LOOP_FORWARD`、`loop_begin`、`loop_end` | WAV 回退循环 | `loop_begin/end` 单位（帧还是样本）、是否包含 end 帧 | 以引擎文档为准；整文件循环只设 0→总帧数 |
| G-07 | `AudioEffectCompressor`：`threshold`、`ratio`、`attack_us`、`release_ms`、`sidechain` | Music/SFX 压缩与 duck | `sidechain` 是否可用/语义；阈值单位 dBFS；属性名 | 不使用 sidechain，改用 Tween 调 `AudioServer.set_bus_volume_db`；保留压缩参数 |
| G-08 | `AudioEffectLowPassFilter`（cutoff/resonance）+ `AudioServer.set_bus_effect_enabled` 或 bypass | C2 低谷 1200Hz、暂停 800Hz | 效果器类名、cutoff 单位、enable/bypass 方法 | 用独立 `MusicLowPass` 总线或在 player 层切流；不改变 C2 听感目标 |
| G-09 | `AudioEffectLimiter` / `AudioEffectHardLimiter` 及 ceiling 属性 | Master -1 dBTP | 当前版本应使用哪个类、ceiling 属性名及单位 | 改用压缩器 + 导出前峰值控制；不省掉 -1 dBTP 验收 |
| G-10 | `AudioServer.get_time_to_next_mix()`、`get_time_since_last_mix()`、`get_output_latency()` | 小节对齐、P1/P2 同帧、延迟诊断 | 是否存在、返回单位、Android 上是否有效 | 用 `play()` 同帧 + 每小节位置校验；延迟由 06 真机录音/日志测 |
| G-11 | `linear_to_db()` / `db_to_linear()` 全局函数 | 0–100→dB 曲线 | 函数名/可用性 | 用 `30.0 * log(p/100.0) / log(10.0)` 直接算 dB |
| G-12 | Tween：`tween_property(player, "volume_db", ...)`；总线淡入淡出用 `tween_method` | 0.25s P2 淡入、破防 duck、暂停淡出 | Tween 是否允许对总线值回调，暂停时 `process_mode` 是否继续 | 用 `_process` 或 `AudioManager` 内部计时器做 dB 插值 |
| G-13 | `AudioStreamPlayer.max_polyphony` / 16 路 `sfx_pool` | 同资产 ≤3 并发、总 SFX 16、P0 抢占 | 版本是否支持 `max_polyphony`、与手动 pool 的取舍 | 用 16 个固定 `AudioStreamPlayer` 复用池，不依赖 `max_polyphony` |
| G-14 | `Node.process_mode = PROCESS_MODE_ALWAYS`、失焦通知 | autoload AudioManager 在暂停时仍处理淡出/duck | 暂停用 `get_tree().paused` 还是 bus 低通；焦点通知常量名 | 暂停只切 bus 低通不暂停 AudioManager；失焦用平台通知/默认恢复策略 |
| G-15 | 资源加载与内存：`preload` / `load` / `ResourceLoader`、OGG 流式 | 预估 2 个 Boss stem 的音频内存；C2 预取 | Godot 是否流式解码 OGG、整段解码时内存量、是否需 `load_threaded_request` | 若整段解码超 24MB：BGM 降 32kHz 或 P2 层单声道；由 06 复测 |
| G-16 | 诊断：`AudioServer.get_bus_peak_volume_left_db/right_db` 等 | 06 回填峰值/掉音/爆音证据 | 可用接口、刷新频率 | 由 06 用外录/系统日志 + 游戏内峰值记录替代 |

### 3.1 03 必须先回复的 6 项

1. **G-01**：当前 Godot 具体版本与 Android 导出模板。
2. **G-02/G-03**：5 条总线是否可用静态 `default_bus_layout.tres` 固定；`set_bus_send` 参数与 UI/Ambience→SFX 的写法。
3. **G-04/G-05**：`AudioStreamPlayer.finished` 对 OGG 是否可靠；OGG 整文件循环接缝与 `seek` 精度。
4. **G-07/G-08/G-09**：Compressor sidechain、LowPass bypass、Limiter/HardLimiter 类名与属性。
5. **G-10**：`get_time_to_next_mix` / `get_output_latency` 是否可用；Boss 双 stem 同帧起播的推荐写法。
6. **G-14/G-15**：autoload 与暂停/失焦的 `process_mode`；OGG 是否整段解码及内存估算。

---

## 4. 仍需 03/06 确认的项

### 03 代码/关卡接口

- Godot 版本、总线布局资源、autoload `AudioManager` 的初始化顺序与暂停行为（G-01–G-03、G-14）。
- OGG 循环/整段解码/`finished`/`seek` 行为与 Boss 双 stem 同步方式（G-04–G-06、G-10、G-15）。
- 效果器类名与属性、`sidechain`/LowPass/Limiter 的版本差异（G-07–G-09）。
- `boss_action_finished` 信号或等价状态：HP≤420 只置 pending，招式结束才切 P2。此信号属 02/03 既有口径，非 v0.1.1 新增。

### 06 QA/机型/商店

- 2–4GB Android 扬声器/耳机实测 `LUFS-I`、True Peak、10 次循环接缝、P1→P2 切换延迟、掉音/爆音、音频内存增量，按 v0.1 §8 回填（X-12）。
- 不把模拟器结果当最终真机结论；设备未到位前，第 8 节保持 `待实测`。
- 若实测不达标，按 D34 先降动态（压缩/duck/P2 峰值/尾音），再决定是否降采样/单声道 P2；不达标不静默改曲线公式。

### 04 UI/设置

- 只显示音乐/音效两个 0–100 滑杆；UI/Ambience 不单独暴露滑杆。
- 百分比 → dB 只在音频层计算；04 显示百分比，不需要理解 dB。
- 总线名与曲线已锁定，04 可据此做 v0.2 UI 草案；无需等 03 的 Godot API 名。

---

## 5. 变更记录与未做事项

| 项 | 状态 |
|---|---|
| 总线映射 `Master/Music/SFX/UI/Ambience` | v0.1.1 锁定；`UI`/`Ambience` send = `SFX` |
| UI/Ambience 跟随 SFX | v0.1.1 锁定；不增第三/第四滑杆 |
| 0–100→dB 曲线 `30×log10(p/100)` | v0.1.1 锁定；p=0 静音 |
| 38 个占位音频文件 | **仍未生成**；仅清单 `placeholder_assets_v0.1.csv`，状态 `PLACEHOLDER_PENDING`（T-10 留待制作人授权） |
| Cue sheet / 占位资产清单 | 不改事件、不改数量、不改路径；仍为 v0.1 |
| 音频文件 / 正式代码 / 根目录文档 | 本轮均未修改 |

---

*本文件为 05-音频线程 v0.1.1 历史纸面补充；v0.2 已生效并取代其版本引用。03 API 仍待确认；06 测试/机型按 `01-总控/默认口径-v0.2.md` §9 暂缓至首版 Demo 后。*
