#!/usr/bin/env bash
# 执行型 Agent 入职包安装脚本：把执行规矩核心以标记块写入目标目录的 AGENTS.md
# 用法: bash bootstrap.sh [--target 目录] [--check]
#   --target  目标 agent 的 home/工作目录（默认 $HOME）
#   --check   只检查规矩块是否完整，不写入
set -eu

TARGET="$HOME"
CHECK=0
while [ $# -gt 0 ]; do
  case "$1" in
    --target) TARGET="$2"; shift 2 ;;
    --check) CHECK=1; shift ;;
    *) echo "未知参数: $1" >&2; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CORE="$SCRIPT_DIR/../core/执行规矩核心.md"
VERSION="$(head -1 "$SCRIPT_DIR/../VERSION" 2>/dev/null || echo unknown)"
AGENTS="$TARGET/AGENTS.md"

[ -f "$CORE" ] || { echo "找不到执行规矩核心: $CORE" >&2; exit 1; }
mkdir -p "$TARGET"

python3 - "$CORE" "$AGENTS" "$VERSION" "$CHECK" <<'PY'
import re, shutil, sys, time
from pathlib import Path

core_path, agents_path, version, check = sys.argv[1], Path(sys.argv[2]), sys.argv[3], sys.argv[4] == "1"
core = Path(core_path).read_text(encoding="utf-8").strip()
block = f"<!-- ONBOARDING:BEGIN v{version} -->\n{core}\n<!-- ONBOARDING:END -->"
pattern = re.compile(r"<!-- ONBOARDING:BEGIN.*?<!-- ONBOARDING:END -->", re.S)

old = agents_path.read_text(encoding="utf-8") if agents_path.exists() else ""
m = pattern.search(old)

if check:
    if m and m.group(0) == block:
        print(f"OK 规矩块完整 v{version}: {agents_path}")
        sys.exit(0)
    print(f"NG 规矩块缺失或被改动: {agents_path}")
    sys.exit(1)

if m and m.group(0) == block:
    print(f"已是最新 v{version}，无需重复安装: {agents_path}")
    sys.exit(0)

if agents_path.exists():
    backup = agents_path.with_suffix(f".md.bak-{time.strftime('%Y%m%d%H%M%S')}")
    shutil.copy2(agents_path, backup)
    print(f"已备份原文件: {backup}")

new = pattern.sub(block, old, count=1) if m else block + "\n\n" + old
agents_path.write_text(new, encoding="utf-8")
print(f"执行规矩核心 v{version} 已写入: {agents_path}")
PY
