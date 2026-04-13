#!/usr/bin/env python3
"""lore_fragments.md → game/data/fragments/fragments.json 変換スクリプト.

入力フォーマット (1行1断片):
    [N] **断片名**（種別：文/絵/音）／本文／*隠しタグ*

隠しタグは任意。/ または ／ を区切り文字として許容する。
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "docs" / "lore_fragments.md"
DST = ROOT / "game" / "data" / "fragments" / "fragments.json"

LINE_RE = re.compile(
    r"^\[(?P<id>\d+)\]\s*\*\*(?P<name>[^*]+)\*\*"
    r"(?:（(?P<kind>[^）]+)）)?"
    r"\s*[／/]\s*(?P<text>.+?)"
    r"(?:\s*\*(?P<hidden>[^*]+)\*)?\s*$"
)


def parse(src: Path) -> list[dict]:
    fragments: list[dict] = []
    for raw in src.read_text(encoding="utf-8").splitlines():
        line = raw.strip()
        if not line.startswith("["):
            continue
        m = LINE_RE.match(line)
        if not m:
            continue
        fragments.append(
            {
                "id": int(m.group("id")),
                "name": m.group("name").strip(),
                "kind": (m.group("kind") or "").strip(),
                "text": m.group("text").strip(),
                "hidden": (m.group("hidden") or "").strip(),
            }
        )
    return fragments


def main() -> int:
    if not SRC.exists():
        print(f"source not found: {SRC}", file=sys.stderr)
        return 1
    fragments = parse(SRC)
    if not fragments:
        print("no fragments parsed; check markdown format", file=sys.stderr)
        return 1
    DST.parent.mkdir(parents=True, exist_ok=True)
    DST.write_text(
        json.dumps(fragments, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"wrote {len(fragments)} fragments → {DST}")
    ids = [f["id"] for f in fragments]
    missing = [i for i in range(1, 101) if i not in ids]
    if missing:
        print(f"warning: missing ids → {missing}", file=sys.stderr)
    return 0


if __name__ == "__main__":
    sys.exit(main())
