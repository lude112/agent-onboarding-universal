#!/usr/bin/env python3
"""执行规矩一致性检查：检查 AGENTS.md 里的规矩块，缺失或被改动就恢复。
用法:
  python3 check_consistency.py [--target 目录]            # 检查并修复一次
  python3 check_consistency.py [--target 目录] --interval 600   # 每 600 秒循环检查
建议挂 cron 或 systemd timer；正常静默，只在修复时打日志。
"""
import argparse
import re
import subprocess
import sys
import time
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
CORE = SCRIPT_DIR.parent / "core" / "执行规矩核心.md"
VERSION = (SCRIPT_DIR.parent / "VERSION").read_text(encoding="utf-8").splitlines()[0].strip()
PATTERN = re.compile(r"<!-- ONBOARDING:BEGIN.*?<!-- ONBOARDING:END -->", re.S)


def expected_block() -> str:
    core = CORE.read_text(encoding="utf-8").strip()
    return f"<!-- ONBOARDING:BEGIN v{VERSION} -->\n{core}\n<!-- ONBOARDING:END -->"


def check_once(target: Path) -> bool:
    agents = target / "AGENTS.md"
    old = agents.read_text(encoding="utf-8") if agents.exists() else ""
    m = PATTERN.search(old)
    if m and m.group(0) == expected_block():
        return True
    print(f"[{time.strftime('%F %T')}] 规矩块异常，恢复中: {agents}", flush=True)
    subprocess.run(
        ["bash", str(SCRIPT_DIR / "bootstrap.sh"), "--target", str(target)],
        check=True,
    )
    return False


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--target", default=str(Path.home()))
    ap.add_argument("--interval", type=int, default=0, help="循环检查间隔秒数，0=只查一次")
    args = ap.parse_args()
    target = Path(args.target).expanduser()
    if args.interval <= 0:
        return 0 if check_once(target) else 1
    while True:
        try:
            check_once(target)
        except Exception as e:  # 一致性检查不能因为一次失败就退出
            print(f"[{time.strftime('%F %T')}] 一致性检查异常: {e}", flush=True)
        time.sleep(args.interval)


if __name__ == "__main__":
    sys.exit(main())
