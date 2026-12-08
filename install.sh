#!/usr/bin/env bash
# Agent Toolbox — 按 plugins.json 里钉住的 commit 拉取源码
#
# 用法：
#   ./install.sh                 拉全部到 ./plugins/
#   ./install.sh --list          只列清单，不下载
#   ./install.sh --only rea,humanizer
#   ./install.sh --dir ~/tools   换个落地目录
#   ./install.sh --refetch       已存在也重新拉
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
MANIFEST="$ROOT/plugins.json"
DEST="${TOOLBOX_PLUGINS_DIR:-$ROOT/plugins}"
ONLY=""
LIST=0
REFETCH=0

die() { printf 'error: %s\n' "$*" >&2; exit 1; }

while [ $# -gt 0 ]; do
  case "$1" in
    --list) LIST=1 ;;
    --only)
      [ $# -ge 2 ] || die "--only 需要一个值，例如 --only rea,humanizer"
      ONLY="$2"; shift ;;
    --dir)
      [ $# -ge 2 ] || die "--dir 需要一个路径"
      DEST="$2"; shift ;;
    --refetch) REFETCH=1 ;;
    -h|--help)
      sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) die "未知参数：$1（--help 看用法）" ;;
  esac
  shift
done

[ -f "$MANIFEST" ] || die "找不到清单：$MANIFEST"
command -v python3 >/dev/null 2>&1 || die "需要 python3 来解析 plugins.json"
command -v git >/dev/null 2>&1 || die "需要 git"

ROWS="$(python3 - "$MANIFEST" <<'PY'
import json, sys
with open(sys.argv[1], encoding="utf-8") as f:
    data = json.load(f)
for p in data["plugins"]:
    print("\t".join([p["id"], p["repo"], p["commit"], p["branch"], p["name"], p["license"]]))
PY
)"

if [ "$LIST" -eq 1 ]; then
  printf '%-18s %-28s %-14s %-12s %s\n' ID REPO COMMIT LICENSE NAME
  while IFS=$'\t' read -r id repo sha branch name lic; do
    [ -n "$id" ] || continue
    printf '%-18s %-28s %-14s %-12s %s\n' "$id" "$repo" "${sha:0:12}" "$lic" "$name"
  done <<< "$ROWS"
  exit 0
fi

case "$DEST" in
  /*) : ;;
  *) DEST="$PWD/$DEST" ;;
esac
mkdir -p "$DEST"

ok=0; skipped=0; failed=0
while IFS=$'\t' read -r id repo sha branch name lic; do
  [ -n "$id" ] || continue
  if [ -n "$ONLY" ]; then
    case ",$ONLY," in
      *",$id,"*) : ;;
      *) continue ;;
    esac
  fi
  target="$DEST/$id"

  if [ "$REFETCH" -eq 0 ] && [ -d "$target/.git" ] && \
     [ "$(git -C "$target" rev-parse HEAD 2>/dev/null || true)" = "$sha" ]; then
    printf '  ·  %-18s 已是最新\n' "$id"
    skipped=$((skipped + 1))
    continue
  fi

  printf '  →  %-18s %s\n' "$id" "$repo"
  rm -rf "$target"
  mkdir -p "$target"

  if git init -q "$target" 2>/dev/null && \
     git -C "$target" remote add origin "https://github.com/$repo.git" 2>/dev/null && \
     { git -C "$target" fetch -q --depth 1 origin "$sha" 2>/dev/null || \
       git -C "$target" fetch -q --depth 1 origin "$branch" 2>/dev/null; } && \
     git -C "$target" checkout -q FETCH_HEAD 2>/dev/null; then
    got="$(git -C "$target" rev-parse HEAD 2>/dev/null || echo '?')"
    if [ "$got" = "$sha" ]; then
      printf '     ok  %s\n' "${sha:0:12}"
    else
      printf '     ok  %s（上游已前移，清单仍钉 %s）\n' "${got:0:12}" "${sha:0:12}"
    fi
    ok=$((ok + 1))
  else
    printf '     !! 拉取失败，已跳过：%s\n' "$id" >&2
    rm -rf "$target"
    failed=$((failed + 1))
  fi
done <<< "$ROWS"

printf '\n完成：新拉 %d 个，已存在 %d 个，失败 %d 个 → %s\n' "$ok" "$skipped" "$failed" "$DEST"
if [ -f "$ROOT/mcp.example.json" ]; then
  printf '下一步：./install-skills.sh 装 agent 技能；MCP 接法见 README 与 mcp.example.json\n'
fi
exit 0
