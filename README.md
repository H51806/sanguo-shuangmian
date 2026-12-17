# 双面世界 / 三国·无跃 — 项目工作区

本目录是项目的总控工作区，包含策划、数值、UI、音频、美术、QA、发行合规、实验工程、回退快照与发布包。

## 目录说明

- `默认口径-v0.2.md`：当前工作口径（以最新编号版本为准）
- `回退机制.md`、`决策记录.md`、`变更记录.md`：回退流程与台账
- `05-音频/`、`06-QA/`、`07-发行-IAA-合规/`、`08-美术/`、`outputs/`：分线程产出
- `lab/pixel05/`：只读动画管线实验，不作为正式美术风格基线
- `backups/`：本地回退快照，保留在磁盘但不纳入 Git
- `releases/`：开发/候选 APK 包，使用 Git LFS 管理
- `APK静态拆解报告-sanguowuyue-v1.0.0.md`：当前样本包静态检查报告

## Git 与 Git LFS

仓库使用本地 Git，图片、Excel 与 APK 由 Git LFS 管理。

```powershell
git status
git add -A
git commit -m "说明本次改动"
```

关联 GitHub 远程仓库后：

```powershell
git remote add origin <仓库地址>
git push -u origin main
```

> 首次推送前先确认 GitHub 已开启 Git LFS；`.gitignore` 排除了 `.godot/`、`apk-analysis/`、`backups/` 与工具缓存。

## 发布包命名

`releases/sanguowuyue-v<版本>-<dev|rc|release>-<日期>.apk`

每个发布包应在本目录的拆解/测试记录中登记版本、SHA-256 与已知问题。
