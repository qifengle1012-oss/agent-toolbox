#!/usr/bin/env bash
# 把本仓库里属于 agent skill 的项目装进本机 agent（Claude Code / Codex / Cursor）
#
# 用法：
#   ./install-skills.sh                      全装
#   ./install-skills.sh --only humanizer,rea 只装部分
set -euo pipefail

ONLY="all"
case "${1:-}" in
  --only)
    ONLY="${2:-all}" ;;
  -h|--help)
    sed -n '2,7p' "$0" | sed 's/^# \{0,1\}//'
    exit 0 ;;
  "") : ;;
  *) echo "未知参数：$1（--help 看用法）" >&2; exit 1 ;;
esac

command -v npx >/dev/null 2>&1 || { echo "需要 Node.js 18+（npx）" >&2; exit 1; }

run() {
  echo "  →  $*"
  if "$@"; then
    echo "     ok"
  else
    echo "     !! 失败，继续下一项" >&2
  fi
}

want() {
  [ "$ONLY" = "all" ] && return 0
  case ",$ONLY," in *",$1,"*) return 0 ;; *) return 1 ;; esac
}

echo "安装 agent 技能到本机（会写 ~/.claude、~/.codex、~/.cursor 等目录）"
if want humanizer; then run npx -y skills add blader/humanizer --global --agent '*'; fi
if want huashu;    then run npx -y skills add alchaincyf/huashu-design; fi
if want cli-hub;   then run npx -y skills add HKUDS/CLI-Anything --skill cli-hub-meta-skill -g -y; fi
if want ffmpeg;    then run npx -y ffmpeg-skill setup; fi
if want rea;       then run npx -y rea-agents setup; fi
echo "完成，重启 agent 后生效。"
