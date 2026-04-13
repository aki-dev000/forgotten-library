#!/usr/bin/env python3
"""script_chapterNN.md → game/data/chapters/chapterNN.json 変換スクリプト.

各章ファイルから本編シーンのみを抽出し、シーン単位 → 段落(チャンク)単位の
{scene_id, speaker, text} エントリ配列に変換する。

仕様:
- `## シーンN-X：...` をシーン境界として認識
- 本文中で `## 演出メモ` 以降の編集者向けメモは無視
- 段落 (空行で区切られたブロック) を1エントリとする
- 段落の先頭が `**Name**：` で始まるなら speaker=Name, text=以降
- 段落が `[システム：...]` 形式なら speaker="システム"
- 段落が `> ` 引用ブロックなら直前のエントリに連結
- それ以外は地の文 (speaker="")
"""

from __future__ import annotations

import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "docs"
DST_DIR = ROOT / "game" / "data" / "chapters"

SCENE_HEADER_RE = re.compile(r"^##\s*シーン(?P<chap>\d+)-(?P<scene>[\w]+)")
SECTION_END_RE = re.compile(r"^##\s*(演出メモ|文体|解読|次の|文体・整合性)")
SPEAKER_RE = re.compile(r"^\*\*(?P<name>[^*]+)\*\*[：:]\s*(?P<text>.*)$", re.DOTALL)
SYSTEM_RE = re.compile(r"^\[(システム|シ ステム)[：:](?P<text>.+)\]$", re.DOTALL)


def parse_chapter(src: Path, chap_num: int) -> list[dict]:
    text = src.read_text(encoding="utf-8")
    lines = text.splitlines()

    entries: list[dict] = []
    current_scene: str | None = None
    in_body = False
    buffer: list[str] = []

    def flush_buffer() -> None:
        nonlocal buffer
        if not buffer or current_scene is None:
            buffer = []
            return
        block = "\n".join(buffer).strip()
        buffer = []
        if not block:
            return
        # システムメッセージ: [システム：...]
        if block.startswith("[") and block.endswith("]"):
            inner = block[1:-1].strip()
            if inner.startswith(("システム：", "システム:")):
                entries.append(
                    {
                        "scene_id": current_scene,
                        "speaker": "システム",
                        "text": inner.split("：", 1)[-1].strip()
                        if "：" in inner
                        else inner.split(":", 1)[-1].strip(),
                    }
                )
                return
            # [選択肢] 等もシステム扱い
            entries.append(
                {"scene_id": current_scene, "speaker": "システム", "text": inner}
            )
            return
        # 引用ブロック: > 始まり (詩の引用など) → 地の文として連結
        if all(line.startswith(">") or not line.strip() for line in block.splitlines()):
            quoted = "\n".join(
                line.lstrip("> ").rstrip() for line in block.splitlines()
            ).strip()
            entries.append(
                {"scene_id": current_scene, "speaker": "", "text": quoted}
            )
            return
        # 話者付き: **Name**：本文
        m = SPEAKER_RE.match(block)
        if m:
            name = m.group("name").strip()
            body = m.group("text").strip()
            # 「」を剥がす (任意)
            if body.startswith("「") and body.endswith("」"):
                body = body[1:-1]
            entries.append(
                {"scene_id": current_scene, "speaker": name, "text": body}
            )
            return
        # 地の文
        entries.append({"scene_id": current_scene, "speaker": "", "text": block})

    for raw in lines:
        line = raw.rstrip()

        if SECTION_END_RE.match(line):
            flush_buffer()
            in_body = False
            continue

        scene_m = SCENE_HEADER_RE.match(line)
        if scene_m:
            flush_buffer()
            current_scene = "%s-%s" % (scene_m.group("chap"), scene_m.group("scene"))
            in_body = True
            continue

        if not in_body:
            continue

        # 区切り線・テーブル等は無視
        if line.startswith("---"):
            flush_buffer()
            continue

        if line.strip() == "":
            flush_buffer()
            continue

        buffer.append(line)

    flush_buffer()
    return entries


def main() -> int:
    DST_DIR.mkdir(parents=True, exist_ok=True)
    total = 0
    for chap in range(2, 8):
        src = SRC_DIR / f"script_chapter{chap:02d}.md"
        if not src.exists():
            print(f"skip: {src} not found", file=sys.stderr)
            continue
        entries = parse_chapter(src, chap)
        dst = DST_DIR / f"chapter{chap:02d}.json"
        dst.write_text(
            json.dumps(entries, ensure_ascii=False, indent=2) + "\n",
            encoding="utf-8",
        )
        print(f"wrote {len(entries):3d} entries → {dst.name}")
        total += len(entries)
    print(f"total: {total} entries")
    return 0


if __name__ == "__main__":
    sys.exit(main())
