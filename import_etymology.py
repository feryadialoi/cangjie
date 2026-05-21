#!/usr/bin/env python3
"""
import_etymology.py
Imports etymology data from makemeahanzi dictionary.txt into cangjie.sqlite.
"""
import json
import sqlite3
import urllib.request
import os

DB_PATH = "cangjie/cangjie.sqlite"
DICT_URL = "https://raw.githubusercontent.com/skishore/makemeahanzi/master/dictionary.txt"
DICT_CACHE = "/tmp/makemeahanzi_dictionary.txt"

def download():
    if os.path.exists(DICT_CACHE):
        print(f"✓ Using cached dictionary.txt")
        return
    print("Downloading dictionary.txt...")
    urllib.request.urlretrieve(DICT_URL, DICT_CACHE)
    print("✓ Downloaded")

def add_columns(conn):
    cur = conn.cursor()
    cols = [r[1] for r in cur.execute("PRAGMA table_info(characters)").fetchall()]
    for col in ("etymology_type", "etymology_hint"):
        if col not in cols:
            cur.execute(f"ALTER TABLE characters ADD COLUMN {col} TEXT NOT NULL DEFAULT ''")
            print(f"✓ Added {col} column")
    conn.commit()

def import_etymology(conn):
    cur = conn.cursor()
    our_chars = set(r[0] for r in cur.execute("SELECT character FROM characters").fetchall())

    updated = 0
    with open(DICT_CACHE) as f:
        for line in f:
            d = json.loads(line.strip())
            char = d.get("character", "")
            if char not in our_chars:
                continue
            etym = d.get("etymology")
            if not etym:
                continue
            etype = etym.get("type", "")
            hint = etym.get("hint", "").replace("\xa0", " ").strip()
            if not hint:
                continue
            cur.execute(
                "UPDATE characters SET etymology_type = ?, etymology_hint = ? WHERE character = ?",
                (etype, hint, char)
            )
            updated += 1

    conn.commit()
    print(f"✓ Updated etymology for {updated} characters")

if __name__ == "__main__":
    download()
    conn = sqlite3.connect(DB_PATH)
    add_columns(conn)
    import_etymology(conn)
    count = conn.execute("SELECT COUNT(*) FROM characters WHERE etymology_hint != ''").fetchone()[0]
    print(f"\n📊 {count} characters now have etymology data")
    conn.close()
