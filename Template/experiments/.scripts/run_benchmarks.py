#!/usr/bin/env python3

import argparse
import concurrent.futures
import csv
import subprocess
from pathlib import Path


def _run_once(
    suite: str,
    bin_path: str,
    inst: Path,
    timeout: int,
) -> list[str] | None:
    proc = subprocess.run(
        [bin_path, str(inst)],
        capture_output=True,
        text=True,
        timeout=timeout,
        check=True,
    )
    parts = proc.stdout.strip().split(",")
    if len(parts) == 4:
        return [suite, inst.stem, *parts]
    return None


def main() -> None:
    parser = argparse.ArgumentParser(description="Run benchmark suite.")
    parser.add_argument("--suite", choices=["ic", "book"], required=True)
    parser.add_argument("--bin", required=True)
    parser.add_argument("--instances-dir", required=True)
    parser.add_argument("--out-dir", required=True)
    parser.add_argument("--repeats", type=int, default=2)
    parser.add_argument("--timeout", type=int, default=16)
    parser.add_argument("--workers", type=int, default=1)
    args = parser.parse_args()

    if args.repeats < 1:
        parser.error("--repeats must be >= 1")
    if args.workers < 1:
        parser.error("--workers must be >= 1")

    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    instances = sorted(Path(args.instances_dir).glob("*.dat"))
    tasks = [inst for inst in instances for _ in range(args.repeats)]

    rows: list[list[str]] = []
    if args.workers > 1 and len(tasks) > 1:
        with concurrent.futures.ThreadPoolExecutor(max_workers=args.workers) as pool:
            results = pool.map(
                lambda inst: _run_once(args.suite, args.bin, inst, args.timeout),
                tasks,
            )
            for row in results:
                if row is not None:
                    rows.append(row)
    else:
        for inst in tasks:
            row = _run_once(args.suite, args.bin, inst, args.timeout)
            if row is not None:
                rows.append(row)

    csv_path = out_dir / "results.csv"
    with csv_path.open("w", newline="", encoding="utf-8") as fh:
        writer = csv.writer(fh)
        writer.writerow(["suite", "instance", "algorithm", "size", "time_ms", "result"])
        writer.writerows(rows)


if __name__ == "__main__":
    main()
