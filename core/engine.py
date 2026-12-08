"""Bounded experimentation loop controller with escalation and stuck detection."""

from __future__ import annotations

from dataclasses import dataclass
from pathlib import Path

from core.adapters import AgentAdapter
from core.isolation import WorktreeIsolation
from core.ledger import ResponsibilityLedger
from core.verifier import Verifier, VerifyResult


@dataclass
class RunResult:
    passed: bool
    iterations: int
    reason: str
    diff: str


class ExperimentEngine:
    """Runs bounded, isolated, verified experimentation loops."""

    def __init__(
        self,
        repo_root: Path | str,
        adapters: list[AgentAdapter],
        verifier: Verifier,
        ledger: ResponsibilityLedger,
        max_iterations: int = 5,
        escalate_after: int = 2,
    ) -> None:
        self.repo_root = Path(repo_root)
        self.adapters = sorted(adapters, key=lambda a: a.tier)
        self.verifier = verifier
        self.ledger = ledger
        self.max_iterations = max_iterations
        self.escalate_after = escalate_after

    def run(self, bot_id: str, task: str, experiment_name: str = "exp-1") -> RunResult:
        iso = WorktreeIsolation(self.repo_root, experiment_name)
        worktree = iso.create()
        self.ledger.update_status(bot_id, "working", f"Starting: {task[:60]}")
        self.ledger.record("run_started", {"bot_id": bot_id, "task": task, "worktree": str(worktree)})

        try:
            baseline = self.verifier.run(worktree)
            if baseline.passed:
                self.ledger.update_status(bot_id, "passed", "Baseline already passes")
                return RunResult(passed=True, iterations=0, reason="baseline_passed", diff="")

            last_sig = baseline.error_signature
            repeat_count = 0
            adapter_idx = 0
            last_verify = baseline

            for i in range(1, self.max_iterations + 1):
                adapter = self.adapters[min(adapter_idx, len(self.adapters) - 1)]
                prompt = self._build_delta_prompt(task, last_verify, iso.diff(), i)
                self.ledger.update_status(bot_id, "working", f"Iter {i}/{self.max_iterations} ({adapter.name})")

                resp = adapter.run(prompt, cwd=worktree)
                if resp.rate_limited:
                    self.ledger.record("rate_limited", {"bot_id": bot_id, "adapter": adapter.name, "iter": i})
                    adapter_idx += 1
                    if adapter_idx >= len(self.adapters):
                        self.ledger.update_status(bot_id, "rate_limited", "All adapters rate-limited")
                        return RunResult(passed=False, iterations=i, reason="all_rate_limited", diff="")
                    continue

                verify = self.verifier.run(worktree)
                self.ledger.record(
                    "iteration_verified",
                    {
                        "bot_id": bot_id,
                        "iter": i,
                        "adapter": adapter.name,
                        "passed": verify.passed,
                        "error_sig": verify.error_signature,
                    },
                )

                if verify.passed:
                    diff = iso.diff()
                    self.ledger.update_status(bot_id, "passed", f"Passed in {i} iter(s)")
                    return RunResult(passed=True, iterations=i, reason="verified_pass", diff=diff)

                if verify.error_signature == last_sig:
                    repeat_count += 1
                else:
                    repeat_count = 0
                    last_sig = verify.error_signature

                if repeat_count >= 1 or i >= self.escalate_after:
                    adapter_idx = min(adapter_idx + 1, len(self.adapters) - 1)

                last_verify = verify

            self.ledger.update_status(bot_id, "failed", f"Max iterations ({self.max_iterations}) reached")
            return RunResult(passed=False, iterations=self.max_iterations, reason="max_iterations", diff="")
        finally:
            iso.teardown()

    @staticmethod
    def _build_delta_prompt(task: str, verify: VerifyResult, diff: str, iteration: int) -> str:
        tail = "\n".join((verify.stderr or verify.stdout).splitlines()[-15:])
        return (
            f"Task: {task}\n"
            f"Iteration: {iteration}\n"
            f"Failing exit code: {verify.exit_code}\n"
            f"Error tail:\n{tail}\n\n"
            f"Current diff:\n{diff[:2000]}"
        )
