#!/usr/bin/env python3

import argparse
import csv
import sys
from collections import defaultdict
from pathlib import Path


def _plot_suite(csv_path: Path, out_pdf: Path, title: str, plt) -> bool:
    if not csv_path.exists():
        print(f"[plot_charts] Skipping {csv_path}: file not found.", file=sys.stderr)
        return False

    grouped: dict[str, list[tuple[int, float]]] = defaultdict(list)
    with csv_path.open("r", encoding="utf-8") as fh:
        for row in csv.DictReader(fh):
            try:
                size = int(row["size"])
                time_ms = float(row["time_ms"])
            except (KeyError, ValueError):
                continue
            grouped[row.get("algorithm", "default")].append((size, time_ms))

    if not grouped:
        print(f"[plot_charts] Skipping {csv_path}: no numeric rows found.", file=sys.stderr)
        return False

    fig, ax = plt.subplots(figsize=(6.4, 3.8))
    for algo, pairs in sorted(grouped.items()):
        by_size: dict[int, list[float]] = defaultdict(list)
        for size, val in pairs:
            by_size[size].append(val)
        xs = sorted(by_size)
        ys = [sum(by_size[x]) / len(by_size[x]) for x in xs]
        ax.plot(xs, ys, marker="o", label=algo)

    ax.set_title(title)
    ax.set_xlabel("Tamanho da instância")
    ax.set_ylabel("Tempo médio (ms)")
    ax.grid(True, linestyle="--", alpha=0.4)
    ax.legend()
    fig.tight_layout()

    out_pdf.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(out_pdf)
    plt.close(fig)
    print(f"[plot_charts] Generated {out_pdf}")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(
        description=(
            "Generate benchmark PDF charts from results/<suite>/results.csv "
            "(requires optional dependency matplotlib)."
        )
    )
    parser.add_argument("--suite", choices=["ic", "book", "all"], default="all")
    parser.add_argument("--results-dir", default="results")
    args = parser.parse_args()

    try:
        import matplotlib

        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
    except ImportError:
        print(
            "[plot_charts] matplotlib is not installed; skipping chart generation. "
            "Install matplotlib to enable PDF plots.",
            file=sys.stderr,
        )
        return 0

    root = Path.cwd().resolve().parent
    results_dir = Path(args.results_dir)
    specs = []
    if args.suite in ("ic", "all"):
        specs.append((
            results_dir / "ic" / "results.csv",
            root / "latex/figures/benchmark_results.pdf",
            "Benchmark Results (IC)",
        ))
    if args.suite in ("book", "all"):
        specs.append((
            results_dir / "book" / "results.csv",
            root / "latex/book/figures/benchmark_results.pdf",
            "Benchmark Results (Book)",
        ))

    generated = sum(1 for csv_p, out_p, title in specs if _plot_suite(csv_p, out_p, title, plt))
    if generated == 0:
        print("[plot_charts] No charts generated (no benchmark CSV data available).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
