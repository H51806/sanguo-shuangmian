# APK 静态拆解报告：sanguowuyue v1.0.0

> 结论：这是一份**开发阶段可运行原型包**，不是可上架正式包。引擎为 Godot 4.4.1，当前内容以几何占位/代码驱动为主，没有正式图片/音频资源，也没有正式广告或统计 SDK。包名、应用名、签名、Manifest 组件和图标资源均有上架前待修项。

## 1. 样本信息

| 项目 | 结果 |
|------|------|
| 原始文件 | `C:\Users\feng\Documents\xwechat_files\wxid_l1gi5vhcfzod22_3ee1\msg\file\2026-12\sanguo_wuyue.apk.1(1).1` |
| 文件大小 | 25,505,096 字节（约 24.32 MiB） |
| 修改时间 | 2026-12-17 21:44:58 |
| SHA-256 | `4709767EE52A7AF68F7D58098678FD8D2DBFDADE220EE8EE11BCB8A4C29B14DB` |
| 分析方式 | 仅静态拆包与构建工具检查；**未安装、未运行、未联网、未做动态安全测试** |
| 解包产物 | `apk-analysis/sanguo_wuyue/`（临时分析目录，已加入 `.gitignore`） |

## 2. 应用与版本

| 项目 | 结果 | 判断 |
|------|------|------|
| 包名 | `com.example.sanguowuyue` | 示例包名，上架前必须更换 |
| versionCode | `1` | 可重新编号 |
| versionName | `1.0.0` | 可重定 |
| 应用显示名 | `sanguowuyue`（各语言均同） | 英文/拼音占位，需改正式中文名 |
| 入口 Activity | `com.godot.game.GodotApp` | Godot 默认入口 |
| 屏幕方向 | `screenOrientation=0` | 横屏 |
| minSdk | 21 | Android 5.0 起 |
| targetSdk / compileSdk | 34 / 34 | 对应 Android 14 |
| 打包平台版本 | 14 / API 34 | — |
| debuggable | 未发现 | 看起来是 release 构建 |
| allowBackup | `false` | — |
| extractNativeLibs | `true` | — |

## 3. 安装与运行条件

| 项目 | 结果 | 影响 |
|------|------|------|
| ABI | 仅 `arm64-v8a` | 只支持 64 位 ARM；不含 `armeabi-v7a` 和 x86/x86_64 |
| Native 库 | `libgodot_android.so`（约 65.9 MB）、`libc++_shared.so`（约 6.6 MB） | Godot 原生运行库 |
| 图形要求 | 要求 OpenGL ES 3.0 | 低端/老设备需实机验证 |
| 权限 | Manifest 中未声明 `uses-permission`，无 INTERNET 权限 | 当前无网络、无广告加载、无联网上报 |

> 仅 `arm64-v8a` 会排除一部分仍在使用 32 位系统的低端 Android 设备。是否补 `armeabi-v7a`，需结合目标机型矩阵和包体预算决定。

## 4. 签名与对齐

| 项目 | 结果 |
|------|------|
| 签名校验（apksigner） | 通过；v1/v2/v3 均为 `true`，v3.1/v4 为 `false` |
| 签名者数量 | 1 |
| 证书主题 | `CN=MobileGame, OU=Dev, O=Personal, L=Unknown, ST=Unknown, C=CN` |
| 证书算法 | RSA 2048 |
| 证书 SHA-256 | `34133b98502c491a482aff548e4f8586f089939a0f349379cc21dfdd95310b3a` |
| 证书有效期 | 2026-12-09 至 2054-04-26 |
| zipalign 4 字节校验 | 通过 |

结论：是**个人开发签名证书**，不是商店正式签名证书。后续发行前应确定正式签名方案；一旦上架，签名密钥必须安全保存，否则无法更新。

## 5. Manifest 与组件检查

### 5.1 已确认问题

1. **两个 Provider 共用同一个 authority**
   - `androidx.core.content.FileProvider` → `com.example.sanguowuyue.fileprovider`
   - `androidx.startup.InitializationProvider` → `com.example.sanguowuyue.fileprovider`
   - 正常应分别为 `.fileprovider` 与 `.androidx-startup`。
   - 风险：其中一个 Provider 可能被系统跳过或初始化异常；需修正为唯一 authority，并在真机安装后看 logcat 确认。
2. **themed icon 资源缺失**
   - `aapt2` 警告：`mipmap/themed_icon` 指向 `res/mipmap-anydpi-v26/themed_icon.xml`，但该路径不存在。
   - 修改：补齐该资源或移除引用，避免启动器/主题图标异常。

### 5.2 上架前需替换/清理

1. 更换 `com.example.sanguowuyue` 包名。
2. 应用名改为正式名称，并补齐商店所需图标/横幅素材。
3. 替换为正式发布签名证书。
4. 修复 Provider authority 冲突。
5. 修复缺失的 themed icon。
6. 视目标机型决定是否补 `armeabi-v7a`。
7. 清理 `global_script_class_cache.cfg` 中的 `res://legacy/slice-v1209/battle/*` 旧类路径缓存；当前导出包内无对应 `legacy` 文件，疑似旧工程残留。
8. 正式商业化前再接入广告 SDK、隐私合规、权限和联网策略；本包当前仍是 `AdStub`。

## 6. SDK 与广告检查

- DEX 类包主要来自：
  - `androidx/*`
  - `org/godotengine/godot`（约 180 个）
  - Kotlin / Coroutines
  - `com/google/android/vending`（约 58 个）
  - 少量 `com/godot/game/*`
- 对常见广告/统计 SDK 前缀做精确扫描，未发现：
  - Taku、穿山甲、优量汇、快手、Sigmob、AppLovin、IronSource、Unity Ads、Firebase Ads、字节、友盟、OAID 等特征。
- `assets/game/scripts` 中只有 `AdStub.gdc`，没有真实广告 SDK 二进制或桥接类。
- 结论：**当前没有正式广告/统计 SDK**，与现有“AdStub 占位”方案一致；上架前若要开 IAA，需要单独接 SDK、SDK 隐私说明、权限与测试流程。

## 7. 引擎与包内资源

| 项目 | 结果 |
|------|------|
| 引擎版本 | Godot `4.4.1.stable` |
| 工程名 | `sanguowuyue` |
| 主场景 | `res://game/scenes/main.tscn` |
| 渲染器 | `GL Compatibility` |
| 章节字符串 | `第一章：桃园村`、`黄巾营寨`、`巨鹿城道`、`张角祭坛（数据驱动，几何占位）` |
| Autoload | `GameState`、`EventBus`、`AudioManager`、`AdStub`、`InputHub`、`GameManager` |
| 脚本/场景/主题/配置 | `assets` 约 51 个文件 |
| 美术/音频资源 | **除 `icon.svg` 外，没有正式游戏图片或音频** |
| 脚本形态 | `.gdc` 为 Godot 编译/压缩字节码；未做反编译，无法据此评审 GDScript 实现质量 |

### 已识别的脚本模块

`main`、`game_manager`、`hud`、`boss`、`enemy`、`player`、`projectile`、`shockwave`、`banner`、`pickup`、`fx`、`input_hub`、`level_data`。

判断：当前安装包处于**可装、可看原型**的早期阶段；用于验证工程打包与基础战斗流程可以，但不能代表最终美术/音频/商业化完成度，也不能作为正式发布候选包。

## 8. 建议下一步

1. 先让代码负责人修 Manifest 的两个确定问题，并重新出包。
2. 新包保留版本号、SHA-256、打包配置和测试记录；每次正式候选包都入 `releases/` 并更新本报告附表。
3. 真机安装后重点看：启动是否崩溃、横屏/安全区、触控输入、存档、WebView/Provider 是否报错、音频与关卡切换。
4. 在正式商业化方案确定前，不把广告 SDK 接入混入核心玩法修复提交。

---

*本报告只代表对当前 APK 的静态拆解结果；不替代真机 QA、性能测试、代码审计或安全渗透测试。*
