"""Unit tests for Omarchy-bot core modules."""

from __future__ import annotations

import json
import tempfile
import unittest
from pathlib import Path

from core.ledger import ResponsibilityLedger
from core.pc_handler import check_pc_health, read_system_metrics
from core.verifier import Verifier


class TestCore(unittest.TestCase):
    def test_ledger_records_and_updates_status(self) -> None:
        with tempfile.TemporaryDirectory() as tmp:
            ledger = ResponsibilityLedger(tmp)
            ledger.record("test_event", {"ok": True})
            ledger.update_status("coder-1", "working", "Iter 1/5")

            lines = ledger.ledger_path.read_text(encoding="utf-8").strip().splitlines()
            self.assertEqual(len(lines), 1)
            self.assertEqual(json.loads(lines[0])["event"], "test_event")

            status = json.loads(ledger.status_path.read_text(encoding="utf-8"))
            self.assertEqual(status["bots"]["coder-1"]["botStatus"], "working")

    def test_verifier_passes_and_hashes_failures(self) -> None:
        v_ok = Verifier("python3 -c 'print(123)'")
        res_ok = v_ok.run(".")
        self.assertTrue(res_ok.passed)
        self.assertEqual(res_ok.error_signature, "")

        v_fail = Verifier("python3 -c 'import sys; sys.stderr.write(\"boom\\n\"); sys.exit(2)'")
        res_fail = v_fail.run(".")
        self.assertFalse(res_fail.passed)
        self.assertEqual(res_fail.exit_code, 2)
        self.assertTrue(len(res_fail.error_signature) == 12)

    def test_pc_handler_metrics_and_status(self) -> None:
        metrics = read_system_metrics()
        self.assertGreaterEqual(metrics.ram_used_pct, 0.0)
        self.assertLessEqual(metrics.ram_used_pct, 100.0)

        with tempfile.TemporaryDirectory() as tmp:
            ledger = ResponsibilityLedger(tmp)
            check_pc_health(ledger)
            status = json.loads(ledger.status_path.read_text(encoding="utf-8"))
            self.assertIn("pc-Handler", status["bots"])


if __name__ == "__main__":
    unittest.main()
