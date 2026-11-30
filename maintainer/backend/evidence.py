from __future__ import annotations

import hashlib
import json
import platform
import sys
from datetime import datetime, timezone
from pathlib import Path


def digest(value):
    return hashlib.sha256(json.dumps(value, ensure_ascii=False, sort_keys=True).encode()).hexdigest()


def file_hash(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def validate_standard_ambiguity(rows, payload):
    for row in rows:
        if row.get("kind") not in ("oracle_ambiguity", "spec_conflict", "rubric_conflict") or not row.get("reason"):
            raise ValueError("unresolved requires a genuine oracle/spec/rubric kind; candidate contradictions are incorrect claims")
        references = row.get("standard_evidence")
        if not isinstance(references, list) or not references:
            raise ValueError("unresolved requires exact standard_evidence from spec/rubric; candidate features/plan/Markdown are not standards")
        for reference in references:
            source = reference.get("source")
            quote = reference.get("quote")
            text = payload["spec"] if source == "spec" else json.dumps(payload["rubric"], ensure_ascii=False) if source == "rubric" else ""
            if not isinstance(quote, str) or not quote.strip() or quote not in text:
                raise ValueError("unresolved standard quote not found in bound spec/rubric")


def write_json(path, value):
    path = Path(path)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n")


def read_json(root, relative):
    root = Path(root).resolve()
    path = root / relative
    if any(part.is_symlink() for part in [path, *path.parents] if part != root.parent):
        raise ValueError("symbolic link: " + str(relative))
    if root not in path.resolve().parents or path.stat().st_size > 2 * 1024 * 1024:
        raise ValueError("invalid input path/size: " + str(relative))
    value = json.loads(path.read_text())
    if not isinstance(value, dict):
        raise ValueError("JSON root must be an object")
    return value


def metadata(task, submission, entry):
    config = read_json(task, "task.json")
    return {
        "utc": datetime.now(timezone.utc).isoformat(),
        "command": sys.argv,
        "python": platform.python_version(),
        "platform": platform.platform(),
        "task_id": config["task_id"],
        "task_sha256": file_hash(task / "task.json"),
        "spec_sha256": file_hash(task / "public/spec.md"),
        "rtl_sha256": {name: file_hash(task / config["rtl_root"] / name) for name in config["rtl_files"]},
        "submission_sha256": {str(path.relative_to(submission)): file_hash(path) for path in sorted(submission.rglob("*")) if path.is_file() and not path.is_symlink()},
        "entry_sha256": file_hash(entry),
        "status": "provisional",
        "mutant": None,
    }
