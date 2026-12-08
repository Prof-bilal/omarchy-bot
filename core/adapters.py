"""Normalized CLI adapters for subscription-first and free-tier agents."""

from __future__ import annotations

import subprocess
from dataclasses import dataclass
from pathlib import Path


@dataclass
class AgentResponse:
    ok: bool
    rate_limited: bool
    exit_code: int
    output: str
    error: str


class AgentAdapter:
    """Base adapter wrapping an existing terminal coding CLI."""

    def __init__(self, name: str, tier: int, command_template: list[str]) -> None:
        self.name = name
        self.tier = tier
        self.command_template = command_template

    def run(self, prompt: str, cwd: Path | str, timeout_seconds: int = 180) -> AgentResponse:
        cmd = [arg.replace("{prompt}", prompt) for arg in self.command_template]
        try:
            proc = subprocess.run(
                cmd,
                cwd=cwd,
                timeout=timeout_seconds,
                capture_output=True,
                text=True,
            )
            combined = f"{proc.stdout}\n{proc.stderr}".lower()
            rate_limited = any(
                sig in combined for sig in ("rate_limit", "rate limit", "429", "quota", "too many requests")
            )
            return AgentResponse(
                ok=proc.returncode == 0 and not rate_limited,
                rate_limited=rate_limited,
                exit_code=proc.returncode,
                output=proc.stdout,
                error=proc.stderr,
            )
        except FileNotFoundError:
            return AgentResponse(
                ok=False,
                rate_limited=False,
                exit_code=127,
                output="",
                error=f"CLI binary not found for adapter '{self.name}'",
            )
        except subprocess.TimeoutExpired:
            return AgentResponse(
                ok=False,
                rate_limited=False,
                exit_code=124,
                output="",
                error=f"Adapter '{self.name}' timed out after {timeout_seconds}s",
            )


def default_adapters() -> list[AgentAdapter]:
    """3-tier cost ladder: Tier 0/1 free -> Tier 2 paid subscriptions."""
    return [
        AgentAdapter("opencode", tier=1, command_template=["opencode", "run", "--format", "json", "{prompt}"]),
        AgentAdapter("claude", tier=2, command_template=["claude", "-p", "--output-format", "json", "{prompt}"]),
        AgentAdapter("codex", tier=2, command_template=["codex", "exec", "--json", "{prompt}"]),
    ]
