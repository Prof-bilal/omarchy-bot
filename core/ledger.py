"""Responsibility Ledger and live bot status writer."""

from __future__ import annotations

import json
import time
from pathlib import Path
from typing import Any


class ResponsibilityLedger:
    """Append-only JSONL ledger and live status.json for UI/bar consumers."""

    def __init__(self, state_dir: Path | str = ".omarchy_bot") -> None:
        self.state_dir = Path(state_dir)
        self.state_dir.mkdir(parents=True, exist_ok=True)
        self.ledger_path = self.state_dir / "ledger.jsonl"
        self.status_path = self.state_dir / "status.json"

    def record(self, event: str, data: dict[str, Any]) -> None:
        """Append an immutable event record to ledger.jsonl."""
        entry = {
            "ts": time.time(),
            "event": event,
            **data,
        }
        with self.ledger_path.open("a", encoding="utf-8") as f:
            f.write(json.dumps(entry) + "\n")

    def update_status(self, bot_id: str, bot_status: str, detail: str = "", **extra: Any) -> None:
        """Update live status.json for the Omarchy QML bar widget."""
        current: dict[str, Any] = {}
        if self.status_path.exists():
            try:
                current = json.loads(self.status_path.read_text(encoding="utf-8"))
            except (json.JSONDecodeError, OSError):
                current = {}

        bots = current.setdefault("bots", {})
        bots[bot_id] = {
            "botStatus": bot_status,  # idle | working | passed | stabilized | failed | rate_limited | alert
            "detail": detail,
            "updatedAt": time.time(),
            **extra,
        }
        self.status_path.write_text(json.dumps(current, indent=2), encoding="utf-8")
