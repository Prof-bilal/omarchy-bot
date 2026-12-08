"""pc-Handler: zero-cost system telemetry monitor and safe status updater."""

from __future__ import annotations

import shutil
from dataclasses import dataclass
from pathlib import Path

from core.ledger import ResponsibilityLedger


@dataclass
class SystemMetrics:
    ram_used_pct: float
    disk_used_pct: float
    load_1m: float


def read_system_metrics(meminfo_path: Path | str = "/proc/meminfo", loadavg_path: Path | str = "/proc/loadavg") -> SystemMetrics:
    """Read RAM, CPU 1m load, and root disk usage with zero LLM cost."""
    mem_total = 0
    mem_avail = 0
    for line in Path(meminfo_path).read_text(encoding="utf-8").splitlines():
        if line.startswith("MemTotal:"):
            mem_total = int(line.split()[1])
        elif line.startswith("MemAvailable:"):
            mem_avail = int(line.split()[1])
    ram_used_pct = ((mem_total - mem_avail) / mem_total * 100.0) if mem_total > 0 else 0.0

    load_1m = float(Path(loadavg_path).read_text(encoding="utf-8").split()[0])
    usage = shutil.disk_usage("/")
    disk_used_pct = (usage.used / usage.total * 100.0) if usage.total > 0 else 0.0
    return SystemMetrics(ram_used_pct=round(ram_used_pct, 1), disk_used_pct=round(disk_used_pct, 1), load_1m=load_1m)


def check_pc_health(
    ledger: ResponsibilityLedger,
    ram_threshold: float = 85.0,
    disk_threshold: float = 90.0,
) -> SystemMetrics:
    """Evaluate system metrics and update pc-Handler bot status."""
    metrics = read_system_metrics()
    if metrics.ram_used_pct >= ram_threshold or metrics.disk_used_pct >= disk_threshold:
        ledger.update_status(
            "pc-Handler",
            "alert",
            f"RAM {metrics.ram_used_pct}% | Disk {metrics.disk_used_pct}%",
            ram_used_pct=metrics.ram_used_pct,
            disk_used_pct=metrics.disk_used_pct,
            load_1m=metrics.load_1m,
        )
        ledger.record("pc_health_alert", {"ram": metrics.ram_used_pct, "disk": metrics.disk_used_pct})
    else:
        ledger.update_status(
            "pc-Handler",
            "idle",
            f"RAM {metrics.ram_used_pct}% | Disk {metrics.disk_used_pct}%",
            ram_used_pct=metrics.ram_used_pct,
            disk_used_pct=metrics.disk_used_pct,
            load_1m=metrics.load_1m,
        )
    return metrics
