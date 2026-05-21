#!/usr/bin/env python3
"""
import_strokes.py
Downloads makemeahanzi graphics.txt and imports real stroke order data
into cangjie.sqlite for all characters in our DB.

Usage:
    python3 import_strokes.py
"""

import json
import sqlite3
import urllib.request
import os

DB_PATH = "cangjie/cangjie.sqlite"
GRAPHICS_URL = "https://raw.githubusercontent.com/skishore/makemeahanzi/master/graphics.txt"
GRAPHICS_CACHE = "/tmp/makemeahanzi_graphics.txt"

# ── Step 1: Download graphics.txt ────────────────────────────────────────────

def download_graphics():
    if os.path.exists(GRAPHICS_CACHE):
        print(f"✓ Using cached graphics.txt at {GRAPHICS_CACHE}")
        return
    print("Downloading makemeahanzi graphics.txt (~47MB)...")
    urllib.request.urlretrieve(GRAPHICS_URL, GRAPHICS_CACHE)
    print("✓ Downloaded")

# ── Step 2: Parse graphics.txt into a lookup dict ────────────────────────────

def parse_graphics():
    print("Parsing graphics.txt...")
    lookup = {}
    with open(GRAPHICS_CACHE, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            try:
                data = json.loads(line)
                char = data.get("character", "")
                if char:
                    lookup[char] = data
            except json.JSONDecodeError:
                continue
    print(f"✓ Parsed {len(lookup)} characters from makemeahanzi")
    return lookup

# ── Step 3: Update DB ─────────────────────────────────────────────────────────

def update_db(lookup):
    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()

    # Get all characters in our DB
    chars = cur.execute("SELECT id, character FROM characters").fetchall()
    print(f"\nMatching {len(chars)} DB characters against makemeahanzi...")

    # Clear existing strokes (they were CoreText approximations)
    cur.execute("DELETE FROM strokes")

    matched = 0
    unmatched = []

    for char_id, character in chars:
        data = lookup.get(character)
        if not data:
            unmatched.append(character)
            continue

        strokes = data.get("strokes", [])        # SVG path strings
        medians = data.get("medians", [])         # center-line points per stroke

        for i, (path, median) in enumerate(zip(strokes, medians)):
            stroke_id = f"{char_id}_s{i}"
            # Encode median as JSON string for storage
            median_json = json.dumps(median)
            cur.execute("""
                INSERT OR REPLACE INTO strokes (id, character_id, stroke_order, path, stroke_type, median)
                VALUES (?, ?, ?, ?, ?, ?)
            """, (stroke_id, char_id, i + 1, path, "svg", median_json))

        matched += 1
        if matched % 200 == 0:
            conn.commit()
            print(f"  {matched}/{len(chars)} matched...")

    conn.commit()
    conn.close()

    print(f"\n✅ Imported strokes for {matched} characters")
    print(f"   No data for {len(unmatched)} characters: {unmatched[:10]}{'...' if len(unmatched) > 10 else ''}")

# ── Step 4: Add median column if missing ─────────────────────────────────────

def ensure_median_column():
    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()
    cols = [r[1] for r in cur.execute("PRAGMA table_info(strokes)").fetchall()]
    if "median" not in cols:
        cur.execute("ALTER TABLE strokes ADD COLUMN median TEXT NOT NULL DEFAULT '[]'")
        print("✓ Added median column to strokes")
    else:
        print("✓ median column already exists")
    conn.commit()
    conn.close()

# ── Main ──────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    ensure_median_column()
    download_graphics()
    lookup = parse_graphics()
    update_db(lookup)

    # Quick stats
    conn = sqlite3.connect(DB_PATH)
    total_strokes = conn.execute("SELECT COUNT(*) FROM strokes").fetchone()[0]
    chars_with_strokes = conn.execute("SELECT COUNT(DISTINCT character_id) FROM strokes").fetchone()[0]
    conn.close()
    print(f"\n📊 DB now has {total_strokes} strokes across {chars_with_strokes} characters")
