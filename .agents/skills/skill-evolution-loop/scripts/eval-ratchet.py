#!/usr/bin/env python3
"""
Kit v2 Skill Evolution Ratchet (Zero external dependencies, Python 3.8+)
Implements E0 static check, snapshot/restore, eval initialization, and E2 blind tally.
"""
import argparse
import json
import os
import re
import shutil
import sys
from datetime import datetime, timezone
from pathlib import Path

SECRET_PATTERNS = [
    re.compile(r"\bsk-[A-Za-z0-9_-]{20,}\b"),
    re.compile(r"\bAKIA[0-9A-Z]{16}\b"),
    re.compile(r"\bghp_[A-Za-z0-9]{30,}\b"),
    re.compile(r"-----BEGIN [A-Z ]*PRIVATE KEY-----"),
]
PERSONAL_PATH_RE = re.compile(r"([A-Za-z]:\\Users\\[^\\\s]+|/Users/[^/\s]+|/home/[^/\s]+)")
LINK_RE = re.compile(r"`((?:references|scripts|evals|templates)/[^`\s]+)`")


def utc_now() -> str:
    return datetime.now(timezone.utc).replace(microsecond=0).isoformat()


def cmd_check(skill_dir: Path) -> int:
    skill_md = skill_dir / "SKILL.md"
    if not skill_md.exists():
        print(f"[FAIL] Missing SKILL.md in {skill_dir}")
        return 1

    text = skill_md.read_text(encoding="utf-8")
    lines = text.splitlines()
    issues = []
    warnings = []

    if len(lines) > 500:
        issues.append(f"SKILL.md has {len(lines)} lines (> 500 line cap)")
    if not text.startswith("---"):
        issues.append("SKILL.md missing YAML frontmatter")

    for i, line in enumerate(lines, 1):
        for pat in SECRET_PATTERNS:
            if pat.search(line):
                issues.append(f"Possible secret at SKILL.md:{i}")
        if PERSONAL_PATH_RE.search(line):
            warnings.append(f"Possible personal local path at SKILL.md:{i}")
        if re.search(r"\b(TODO|FIXME|TBD)\b", line):
            warnings.append(f"Unfinished marker at SKILL.md:{i}")

    for m in LINK_RE.finditer(text):
        rel = m.group(1)
        if not (skill_dir / rel).exists():
            issues.append(f"Broken relative reference: {rel}")

    for w in warnings:
        print(f"[WARN] {w}")
    if issues:
        for iss in issues:
            print(f"[FAIL] {iss}")
        return 1

    print(f"[PASS] E0 static check passed for '{skill_dir.name}' ({len(lines)} lines, {len(text.encode('utf-8'))} bytes).")
    return 0


def cmd_init_eval(skill_dir: Path) -> int:
    eval_dir = skill_dir / "evals"
    eval_dir.mkdir(parents=True, exist_ok=True)
    tp = eval_dir / "test-prompts.json"
    tsv = eval_dir / "results.tsv"

    script_root = Path(__file__).resolve().parent.parent / "evals"
    if not tp.exists():
        tmpl = (script_root / "test-prompts.template.json").read_text(encoding="utf-8")
        tp.write_text(tmpl.replace("<target-skill-name>", skill_dir.name), encoding="utf-8")
        print(f"[CREATED] {tp}")
    else:
        print(f"[EXISTS] {tp}")

    if not tsv.exists():
        shutil.copy2(script_root / "results.template.tsv", tsv)
        print(f"[CREATED] {tsv}")
    else:
        print(f"[EXISTS] {tsv}")
    return 0


def cmd_snapshot(skill_dir: Path) -> int:
    snap_dir = skill_dir / ".ratchet_snapshot"
    if snap_dir.exists():
        shutil.rmtree(snap_dir)
    shutil.copytree(skill_dir, snap_dir, ignore=shutil.ignore_patterns(".ratchet_snapshot", "__pycache__"))
    print(f"[SNAPSHOT] Saved atomic backup to {snap_dir}")
    return 0


def cmd_restore(skill_dir: Path) -> int:
    snap_dir = skill_dir / ".ratchet_snapshot"
    if not snap_dir.exists():
        print(f"[FAIL] No snapshot found at {snap_dir}")
        return 1
    for item in skill_dir.iterdir():
        if item.name in (".ratchet_snapshot", "evals"):
            continue
        if item.is_dir():
            shutil.rmtree(item)
        else:
            item.unlink()
    for item in snap_dir.iterdir():
        if item.name == "evals":
            continue
        dest = skill_dir / item.name
        if item.is_dir():
            shutil.copytree(item, dest)
        else:
            shutil.copy2(item, dest)
    print(f"[RESTORED] Reverted '{skill_dir.name}' from snapshot (preserved evals/results.tsv).")
    return 0


def score_votes(votes: list) -> int:
    """
    Each item: {"winner": "new"|"old"|"tie", "margin": "clear"|"slight"}
    Anti-noise rule: if all non-tie votes are 'slight' and total <= 2, treat net delta as 0 (tie).
    """
    if votes and len(votes) <= 2 and all(v.get("margin") == "slight" for v in votes if v.get("winner") != "tie"):
        return 0
    score = 0
    for v in votes:
        w = v.get("winner")
        weight = 2 if v.get("margin") == "clear" else 1
        if w == "new":
            score += weight
        elif w == "old":
            score -= weight
    return score


def cmd_tally(skill_dir: Path, votes_file: Path, note: str) -> int:
    data = json.loads(votes_file.read_text(encoding="utf-8"))
    dev_score = score_votes(data.get("dev", []))
    holdout_score = score_votes(data.get("holdout", []))

    snap_md = skill_dir / ".ratchet_snapshot" / "SKILL.md"
    new_md = skill_dir / "SKILL.md"
    old_bytes = snap_md.stat().st_size if snap_md.exists() else new_md.stat().st_size
    new_bytes = new_md.stat().st_size

    # Decision rule: holdout veto -> positive net score -> tie goes to shorter
    if holdout_score < 0:
        decision = "REVERT"
        reason = "holdout_regression"
    elif dev_score + holdout_score > 0:
        decision = "KEEP"
        reason = "net_improvement"
    elif dev_score + holdout_score == 0 and new_bytes < old_bytes:
        decision = "KEEP"
        reason = "tie_shorter_wins"
    else:
        decision = "REVERT"
        reason = "no_gain_or_longer_tie"

    tsv = skill_dir / "evals" / "results.tsv"
    if not tsv.exists():
        cmd_init_eval(skill_dir)
    row = f"{utc_now()}\t{skill_dir.name}\ttally\t{decision}\t{dev_score}\t{holdout_score}\t{old_bytes}\t{new_bytes}\t{reason}:{note}\n"
    with tsv.open("a", encoding="utf-8") as f:
        f.write(row)

    print(
        f"[DECISION] {decision} ({reason}) | dev={dev_score}, holdout={holdout_score}, bytes={old_bytes}->{new_bytes}"
    )
    return 0


def main() -> int:
    p = argparse.ArgumentParser(description="Kit v2 Skill Evolution Ratchet")
    sub = p.add_subparsers(dest="cmd", required=True)

    for name in ("check", "init-eval", "snapshot", "restore"):
        sp = sub.add_parser(name)
        sp.add_argument("skill_dir", type=Path)

    sp_tally = sub.add_parser("tally")
    sp_tally.add_argument("skill_dir", type=Path)
    sp_tally.add_argument("votes_json", type=Path)
    sp_tally.add_argument("--note", default="")

    args = p.parse_args()
    if args.cmd == "check":
        return cmd_check(args.skill_dir)
    if args.cmd == "init-eval":
        return cmd_init_eval(args.skill_dir)
    if args.cmd == "snapshot":
        return cmd_snapshot(args.skill_dir)
    if args.cmd == "restore":
        return cmd_restore(args.skill_dir)
    if args.cmd == "tally":
        return cmd_tally(args.skill_dir, args.votes_json, args.note)
    return 1


if __name__ == "__main__":
    sys.exit(main())
