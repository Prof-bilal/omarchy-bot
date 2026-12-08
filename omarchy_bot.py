#!/usr/bin/env python3
"""Omarchy-bot headless CLI entry point."""

from __future__ import annotations

import argparse
import json
import sys

from core.adapters import default_adapters
from core.engine import ExperimentEngine
from core.ledger import ResponsibilityLedger
from core.pc_handler import check_pc_health
from core.verifier import Verifier


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="omarchy-bot", description="Subscription-first AI & system ops layer")
    sub = parser.add_subparsers(dest="cmd", required=True)

    run_p = sub.add_parser("run", help="Run a bounded, isolated coding experiment")
    run_p.add_argument("--task", required=True, help="Task description")
    run_p.add_argument("--verify", required=True, help="Shell command for machine-checkable verification")
    run_p.add_argument("--repo", default=".", help="Target git repository path")
    run_p.add_argument("--max-iterations", type=int, default=5)

    sub.add_parser("pc-handler", help="Run a pc-Handler telemetry check and update status.json")
    sub.add_parser("status", help="Print current live bot status JSON")

    args = parser.parse_args(argv)
    ledger = ResponsibilityLedger()

    if args.cmd == "pc-handler":
        metrics = check_pc_health(ledger)
        print(f"pc-Handler: RAM={metrics.ram_used_pct}% Disk={metrics.disk_used_pct}% Load={metrics.load_1m}")
        return 0

    if args.cmd == "status":
        if ledger.status_path.exists():
            print(ledger.status_path.read_text(encoding="utf-8"))
        else:
            print(json.dumps({"bots": {}}, indent=2))
        return 0

    if args.cmd == "run":
        engine = ExperimentEngine(
            repo_root=args.repo,
            adapters=default_adapters(),
            verifier=Verifier(args.verify),
            ledger=ledger,
            max_iterations=args.max_iterations,
        )
        res = engine.run(bot_id="coder-1", task=args.task)
        print(f"passed={res.passed} iterations={res.iterations} reason={res.reason}")
        return 0 if res.passed else 1

    return 1


if __name__ == "__main__":
    sys.exit(main())
