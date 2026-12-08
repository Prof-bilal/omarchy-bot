"""Git worktree isolation manager so experiments never mutate the live tree."""

from __future__ import annotations

import subprocess
from pathlib import Path


class WorktreeIsolation:
    """Manages an isolated git worktree for a single experiment."""

    def __init__(self, repo_root: Path | str, name: str) -> None:
        self.repo_root = Path(repo_root).resolve()
        self.name = name
        self.branch = f"omarchy-exp/{name}"
        self.worktree_path = self.repo_root / ".omarchy_bot" / "worktrees" / name

    def create(self) -> Path:
        """Create a fresh isolated git worktree."""
        self.worktree_path.parent.mkdir(parents=True, exist_ok=True)
        if self.worktree_path.exists():
            self.reset()
            return self.worktree_path

        subprocess.run(
            ["git", "worktree", "add", "-b", self.branch, str(self.worktree_path)],
            cwd=self.repo_root,
            check=True,
            capture_output=True,
            text=True,
        )
        return self.worktree_path

    def reset(self) -> None:
        """Reset the worktree to a clean HEAD state between failed iterations."""
        if not self.worktree_path.exists():
            return
        subprocess.run(["git", "reset", "--hard", "HEAD"], cwd=self.worktree_path, check=True, capture_output=True)
        subprocess.run(["git", "clean", "-fd"], cwd=self.worktree_path, check=True, capture_output=True)

    def diff(self) -> str:
        """Return the current git diff inside the worktree."""
        if not self.worktree_path.exists():
            return ""
        res = subprocess.run(
            ["git", "diff"],
            cwd=self.worktree_path,
            capture_output=True,
            text=True,
        )
        return res.stdout

    def teardown(self) -> None:
        """Remove the worktree and temporary branch cleanly."""
        if self.worktree_path.exists():
            subprocess.run(
                ["git", "worktree", "remove", "--force", str(self.worktree_path)],
                cwd=self.repo_root,
                capture_output=True,
            )
        subprocess.run(
            ["git", "branch", "-D", self.branch],
            cwd=self.repo_root,
            capture_output=True,
        )
