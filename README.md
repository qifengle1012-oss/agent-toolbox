# Agent Toolbox

把 GitHub 热榜上真正用得上的 AI Agent 工具收进一个仓库：一张表看清每个项目是干什么的、怎么装、怎么接进 Claude / ChatGPT。

收录 **12 个**项目，每个都钉死了 commit（见 [`plugins.tsv`](./plugins.tsv)）。仓库本身只存清单和脚本，源码在跑 `./install.sh` 时才按需拉到 `plugins/`。

> 来源：GitHub 月榜 2026-12 第 7–10 名 + VISLI 周榜 2026.10.19–10.25。★ 与描述均采集于 2026-12-09，仅供选型参考。

## 30 秒上手

```bash
git clone https://github.com/qifengle1012-oss/agent-toolbox.git
cd agent-toolbox

./install.sh --list          # 先看清单，不下载
./install.sh                 # 按钉死的 commit 把 12 个项目拉到 plugins/
./install.sh --only rea,humanizer
./install.sh --dir ~/tools   # 换个落地目录
```

安装脚本只依赖 bash + git（不需要 python / node），每个项目用 `git fetch --depth 1 <commit>` 浅克隆，不会拉整段历史。

想直接装成 agent 技能（Claude Code / Codex / Cursor 通用）：

```bash
./install-skills.sh
```

## 清单

| 榜单 | 项目 | 一句话 | 怎么装 | 协议 |
|------|------|--------|--------|------|
| 月 7 · 71.9k★ | [CLI-Anything Hub](https://github.com/HKUDS/CLI-Anything) | 把任何软件包成 CLI，让 agent 直接操作 | `pip install cli-anything-hub` → `cli-hub install <name>` | Apache-2.0 |
| 月 8 · 13.6k★ | [sculta](https://github.com/wrong-nebula/sculta) | 1.2 MB 纯 Rust 无头 Blender，给 agent 做 3D 建模 | `npx -y sculta-3d eval ...`；MCP：`npx -y -p sculta-3d sculta-mcp` | GPL-3.0 |
| 月 9 · 78.3k★ | [humanizer](https://github.com/blader/humanizer) | 去掉 AI 文风，让文字像人写的 | `npx skills add blader/humanizer --global --agent '*'` | MIT |
| 月 10 · 15.2k★ | [ffmpeg-skill](https://github.com/kajisho5/ffmpeg-skill) | 41 个本地 FFmpeg 剪辑工具接进编程代理 | `npx ffmpeg-skill setup` → `npx ffmpeg-skill` | MIT |
| 周 01 · 9.5k★ | [手机去广告](https://github.com/rddmwmddr/android-ad-cleaner) | 关掉国产安卓的广告、热搜、资讯推荐和营销推送 | `pip3 install -r requirements.txt` → `python3 tool/run.py devices` → `... check` → `... recipe` | MIT |
| 周 02 · 63.9k★ | [CleanYourTV](https://github.com/Gathin23/cleanyourtv) | 给安卓电视去广告，换成 Apple TV 式桌面 | 交给 Claude Code 按 README 三步跑（需 Python3 + JDK 17–22 + Android SDK 34） | 自定义，见仓库 LICENSE |
| 周 03 · 5.7k★ | [词光 Word Atlas](https://github.com/designfuchen/word-atlas) | 每个单词配一幅画的雅思背词站，7298 词 + FSRS 复习 | `npm ci && npm run dev` → http://localhost:5188 | MIT |
| 周 04 · 124.5k★ | [VoiceStudio](https://github.com/debpalash/VoiceStudio) | 装在自己电脑上的 ElevenLabs：克隆、配音、转写，646 语言 | `curl -fsSL https://voicestudio.sh/install \| sh` | AGPL-3.0 |
| 周 05 · 11.1k★ | [Cindy](https://github.com/makecindy/cindy) | 开箱即用的 AI 助理，手机上能接着电脑的活干 | https://cindy.app/download | Apache-2.0 |
| 周 06 · 31.9k★ | [Huashu Design](https://github.com/alchaincyf/huashu-design) | 一句话出网页、原型、可编辑 PPTX、信息图 | `npx skills add alchaincyf/huashu-design` | MIT |
| 周 07 · 66.4k★ | [DeepTutor](https://github.com/HKUDS/DeepTutor) | 把学习资料变成会出题的 AI 私教 | `pip install -U "deeptutor[full]"` | Apache-2.0 |
| 周 08 · 493.4k★ | [REA](https://github.com/morluto/rea) | 让 AI 拆解任何软件，看懂功能怎么实现 | `npx rea-agents setup` | MIT |

## 明天在电脑上怎么“接上”

先说清楚：**网页版 ChatGPT / claude.ai 不能直接连接一个 GitHub 仓库**——它最多读 README，拿不到这些工具的执行能力。真要“连上”，用下面两条路，都是在你电脑上跑。

### 1. Claude Code / Codex CLI / Cursor（推荐）

```bash
git clone https://github.com/qifengle1012-oss/agent-toolbox.git
cd agent-toolbox
./install.sh            # 源码 → plugins/
./install-skills.sh     # 技能 → ~/.claude、~/.codex、~/.cursor 等
```

在仓库里打开 agent 后，它会自动读到根目录的 [`AGENTS.md`](./AGENTS.md)（Claude Code 读 [`CLAUDE.md`](./CLAUDE.md)），知道这套东西怎么装、每个工具有什么边界。之后你就可以说“用 ffmpeg-skill 把这段视频剪一下”这种话。

### 2. Claude Desktop / ChatGPT 桌面版（MCP 连接器）

- **sculta**：把 [`mcp.example.json`](./mcp.example.json) 里的 `mcpServers` 段粘进客户端配置即可（Claude Desktop：Settings → Developer → Edit Config）。
- **ffmpeg-skill**：跑过一次 `npx ffmpeg-skill setup` 后，README 的 MCP 一节给了本地 `python3 .../mcp/server.py` 的接法。
- **REA**：`npx rea-agents setup` 会自动注册 MCP server。
- 其余项目不是 MCP server，走各自 CLI / App。

> 不同客户端版本入口会变；配置的实质都是“给客户端一个可执行命令 + 参数”，本仓库的 `mcp.example.json` 就是照这个格式写的。

## 目录

```
agent-toolbox/
├── README.md           # 你正在读的索引
├── AGENTS.md           # 给 AI agent 的说明书（装什么、别碰什么）
├── CLAUDE.md           # 指向 AGENTS.md 的短入口
├── plugins.tsv         # 清单：id / rank / repo / commit / branch / name / license / summary
├── install.sh          # 按清单浅克隆到 plugins/
├── install-skills.sh   # 把 skill 类项目装进本机 agent
├── mcp.example.json    # MCP 客户端配置样例
└── plugins/            # 安装产物，已 gitignore
```

## 注意

- **体积**：12 个全拉可能几个 GB（VoiceStudio、Cindy、DeepTutor 都不小）。不确定就先 `--only` 挑几个。
- **会改设备状态的**：`android-ad-cleaner` 通过 ADB 改手机设置（先 `backup`，还原见 `docs/05-还原.md`）；`CleanYourTV` 会构建 launcher 并卸电视上的包。都先看清楚再跑。
- **协议**：VoiceStudio 是 AGPL-3.0（联网给他人用需开源改动）；sculta 是 GPL-3.0；CleanYourTV 是自定义协议，商用前看 LICENSE。
- **要模型 Key 的**：DeepTutor 需填 DeepSeek / 通义 / Ollama；Cindy 客户端免费但模型按各家计费。

## 维护

上游更新后想跟：

```bash
./install.sh --refetch   # 重新按清单拉
```

想换版本，就改 `plugins.tsv` 里对应项目的 `commit`，再 `./install.sh --only <id> --refetch`。
