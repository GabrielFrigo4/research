#!/usr/bin/env python3
# ----------------------------------------------------------------
# Tests: Research Template Smoke Verification Suite
# ----------------------------------------------------------------
"""Minimal stdlib smoke tests for Research/Template tooling."""

from __future__ import annotations

import py_compile
import subprocess
import sys
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


class TemplateSmokeTests(unittest.TestCase):
    """Validate template sync scripts, CLI help, and syntax without heavy tools."""

    def _run(self, *args: str) -> subprocess.CompletedProcess[str]:
        return subprocess.run(
            [sys.executable, "-B", *args],
            cwd=ROOT,
            capture_output=True,
            text=True,
            encoding="utf-8",
            errors="replace",
            check=False,
        )

    def test_sync_listings_check(self) -> None:
        proc = self._run(".scripts/sync_listings.py", "--check")
        self.assertEqual(proc.returncode, 0, msg=proc.stdout + proc.stderr)

    def test_build_monolith_check(self) -> None:
        proc = self._run(".scripts/build_monolith.py", "--check")
        self.assertEqual(proc.returncode, 0, msg=proc.stdout + proc.stderr)

    def test_bundle_py_syntax_and_usage(self) -> None:
        bundle_path = ROOT / "implementations" / "bundle.py"
        py_compile.compile(str(bundle_path), doraise=True)
        proc = self._run("implementations/bundle.py")
        self.assertEqual(proc.returncode, 1)
        self.assertIn("Usage:", proc.stderr)

    def test_run_benchmarks_help(self) -> None:
        proc = self._run("experiments/.scripts/run_benchmarks.py", "--help")
        self.assertEqual(proc.returncode, 0, msg=proc.stdout + proc.stderr)
        self.assertIn("--workers", proc.stdout)

    def test_plot_charts_help(self) -> None:
        proc = self._run("experiments/.scripts/plot_charts.py", "--help")
        self.assertEqual(proc.returncode, 0, msg=proc.stdout + proc.stderr)
        self.assertIn("matplotlib", proc.stdout)


if __name__ == "__main__":
    unittest.main()
