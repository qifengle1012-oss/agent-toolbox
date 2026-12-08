# AGENTS.md

本仓库是 **Agent Toolbox**——@qifengle1012-oss 的个人 agent 工具箱：12 个热门开源工具收在一处，附中文说明、钉死的 commit 和一键安装脚本。

## 当用户说“把这些装上 / 帮我配好”

1. 先 `./install.sh --list` 看清单，确认是全装还是 `--only a,b` 挑几个（全装可能几个 GB）。
2. 运行 `./install.sh`。源码落在 `plugins/<id>`，按 `plugins.tsv` 钉的 commit 浅克隆。
3. 问用户要不要装成 agent 技能：要则 `./install-skills.sh`（会写 `~/.claude`、`~/.codex`、`~/.cursor`）。
4. 需要 MCP 的（sculta / ffmpeg-skill / REA），按 `mcp.example.json` 或各自 README 注册到用户用的客户端。
5. 涉及改设备状态的步骤（见下表），先说明再让用户确认，不要替用户直接执行。

## 工具边界

| id | 边界 |
|----|------|
| android-ad-cleaner | 通过 ADB 改安卓手机设置。先 `backup`，再 `check`，最后 `recipe`；还原见项目 `docs/05-还原.md`。 |
| cleanyourtv | 会构建 launcher 并卸载电视上的包。需 Python3 + JDK 17–22 + Android SDK 34。先确认电视型号与可还原性。 |
| voicestudio | AGPL-3.0：若把它的服务联网给他人用，必须开源你的修改。 |
| sculta | GPL-3.0，衍生作品需开源。 |
| deeptutor / cindy | 需要外部模型 API Key 或客户端登录。装完提醒用户填，不要索要用户的 key。 |
| word-atlas | 只在本地跑（localhost:5188）；仓库是开源基础版，不是线上站点源码。 |
| ffmpeg-skill | 纯本地 FFmpeg，不需要 key；会写文件到当前项目目录。 |
| rea | 逆向分析工具，只用于用户自己的软件或有授权的目标。 |

## 清单在哪

- `plugins.tsv`：Tab 分隔，列顺序 `id / rank / repo / commit / branch / name / license / summary`。这是唯一来源，安装脚本零依赖（bash + git）。
- 升级某项目：改它的 `commit`，再 `./install.sh --only <id> --refetch`。
- README 里的表格是给人看的摘要；命令以 `plugins.tsv` 为准。

## 约定

- 不要往仓库里提交 `plugins/`（已 gitignore）。
- 不要改写上游项目文件，改动写在 `plugins/` 之外或提 PR 到上游。
- 回答用户时用中文，术语保留英文原名。
