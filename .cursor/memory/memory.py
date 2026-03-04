#!/usr/bin/env python3
"""
Long-term memory for the platformer vibe-coding environment.
Uses SQLite to persist context across /next runs and sessions.

Usage:
  python .cursor/memory/memory.py init              # Create DB and table
  python .cursor/memory/memory.py read [--last N]   # Print recent memories (default 20)
  python .cursor/memory/memory.py write --type T --summary S [--step N] [--details D] [--files F] [--spec R]
"""
import argparse
import json
import os
import sqlite3
import sys
from datetime import datetime, timezone

DB_NAME = "platformer_memory.db"


def get_db_path(project_root: str) -> str:
    return os.path.join(project_root, ".cursor", "memory", DB_NAME)


def init_db(project_root: str) -> None:
    path = get_db_path(project_root)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    conn = sqlite3.connect(path)
    conn.executescript("""
    CREATE TABLE IF NOT EXISTS memories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        created_at TEXT NOT NULL,
        type TEXT NOT NULL,
        step_number INTEGER,
        summary TEXT NOT NULL,
        details TEXT,
        file_paths TEXT,
        spec_ref TEXT
    );
    CREATE INDEX IF NOT EXISTS idx_memories_created_at ON memories(created_at DESC);
    CREATE INDEX IF NOT EXISTS idx_memories_step ON memories(step_number);
    CREATE INDEX IF NOT EXISTS idx_memories_type ON memories(type);
    """)
    conn.commit()
    conn.close()
    print(f"Initialized: {path}")


def read_memories(project_root: str, last_n: int = 20) -> None:
    path = get_db_path(project_root)
    if not os.path.exists(path):
        print("No memory database yet. Run: python .cursor/memory/memory.py init")
        return
    conn = sqlite3.connect(path)
    conn.row_factory = sqlite3.Row
    rows = conn.execute(
        "SELECT id, created_at, type, step_number, summary, details, file_paths, spec_ref FROM memories ORDER BY id DESC LIMIT ?",
        (last_n,),
    ).fetchall()
    conn.close()
    if not rows:
        print("No memories stored yet.")
        return
    for r in reversed(rows):
        step = f" [step {r['step_number']}]" if r["step_number"] is not None else ""
        print(f"[{r['created_at']}] {r['type']}{step}: {r['summary']}")
        if r["details"]:
            print(f"  details: {r['details'][:200]}{'...' if len(r['details'] or '') > 200 else ''}")
        if r["file_paths"]:
            print(f"  files: {r['file_paths']}")
        if r["spec_ref"]:
            print(f"  spec: {r['spec_ref']}")
        print()


def write_memory(
    project_root: str,
    type_: str,
    summary: str,
    step_number: int | None = None,
    details: str | None = None,
    file_paths: str | None = None,
    spec_ref: str | None = None,
) -> None:
    path = get_db_path(project_root)
    if not os.path.exists(path):
        init_db(project_root)
        path = get_db_path(project_root)
    created_at = datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")
    conn = sqlite3.connect(path)
    conn.execute(
        "INSERT INTO memories (created_at, type, step_number, summary, details, file_paths, spec_ref) VALUES (?, ?, ?, ?, ?, ?, ?)",
        (created_at, type_, step_number, summary, details, file_paths, spec_ref),
    )
    conn.commit()
    conn.close()
    print(f"Saved: {type_} — {summary[:60]}{'...' if len(summary) > 60 else ''}")


def main() -> None:
    project_root = os.environ.get("PLATFORMER_PROJECT_ROOT", os.getcwd())
    parser = argparse.ArgumentParser(description="Platformer long-term memory (SQLite)")
    sub = parser.add_subparsers(dest="cmd", required=True)
    sub.add_parser("init", help="Create DB and table")
    r = sub.add_parser("read", help="Read recent memories")
    r.add_argument("--last", type=int, default=20, help="Last N entries (default 20)")
    w = sub.add_parser("write", help="Write a memory entry")
    w.add_argument("--type", required=True, help="e.g. step_completed, bug_fix, decision, context")
    w.add_argument("--summary", required=True, help="Short summary")
    w.add_argument("--step", type=int, default=None, help="Step number from /next priority list")
    w.add_argument("--details", default=None, help="Optional longer description")
    w.add_argument("--files", default=None, help="Comma-separated file paths or JSON array")
    w.add_argument("--spec", default=None, help="Spec reference e.g. specs/01-mechanics-physics.md")
    args = parser.parse_args()

    if args.cmd == "init":
        init_db(project_root)
    elif args.cmd == "read":
        read_memories(project_root, getattr(args, "last", 20))
    elif args.cmd == "write":
        write_memory(
            project_root,
            args.type,
            args.summary,
            step_number=getattr(args, "step", None),
            details=getattr(args, "details", None),
            file_paths=getattr(args, "files", None),
            spec_ref=getattr(args, "spec", None),
        )


if __name__ == "__main__":
    main()
    sys.exit(0)
