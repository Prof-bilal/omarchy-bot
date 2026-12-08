"""Orchestrator-owned, machine-checkable verifier."""

from __future__ import annotations

import hashlib
import subprocess
from dataclasses import dataclass
from pathlib import Path


@dataclass
class VerifyResult:
    passed: bool
    exit_code: int
    stdout: str
    stderr: str
    error_signature: str


class Verifier:
    """Runs deterministic checks outside the agent turn."""

    def __init__(self, command: str, timeout_seconds: int = 120) -> None:
        self.command = command
        self.timeout_seconds = timeout_seconds

    def run(self, cwd: Path | str) -> VerifyResult:
        """Execute the verifier command and compute a normalized error signature."""
        try:
            proc = subprocess.run(
                self.command,
                shell=True,
                cwd=cwd,
                timeout=self.timeout_seconds,
                capture_output=True,
                text=True,
            )
            passed = proc.returncode == 0
            sig = "" if passed else self._hash_error(proc.stdout, proc.stderr, proc.returncode)
            return VerifyResult(
                passed=passed,
                exit_code=proc.returncode,
                stdout=proc.stdout,
                stderr=proc.stderr,
                error_signature=sig,
            )
        except subprocess.TimeoutExpired:
            return VerifyResult(
                passed=False,
                exit_code=124,
                stdout="",
                stderr=f"Verifier timed out after {self.timeout_seconds}s",
                error_signature="timeout",
            )

    @staticmethod
    def _hash_error(stdout: str, stderr: str, exit_code: int) -> str:
        tail = "\n".join((stderr or stdout).splitlines()[-15:])
        payload = f"{exit_code}:{tail}".encode("utf-8", errors="replace")
        return hashlib.sha256(payload).hexdigest()[:12]
