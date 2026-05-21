#!/usr/bin/env python3
"""
translate_id.py
Translates character and word meanings from English to Indonesian
using Argos Translate (offline, free, no API cost).

Usage:
    python3 translate_id.py
"""

import sqlite3
import argostranslate.package
import argostranslate.translate

DB_PATH = "cangjie/cangjie.sqlite"
FROM_LANG = "en"
TO_LANG = "id"

# ── Step 1: Download & install en→id model if needed ────────────────────────

def ensure_model():
    installed = argostranslate.translate.get_installed_languages()
    installed_codes = [l.code for l in installed]
    if FROM_LANG in installed_codes and TO_LANG in installed_codes:
        from_lang = next(l for l in installed if l.code == FROM_LANG)
        if any(t.to_lang.code == TO_LANG for t in from_lang.translations_from):
            print("✓ en→id model already installed")
            return
    print("Downloading en→id language model (~100MB)...")
    argostranslate.package.update_package_index()
    available = argostranslate.package.get_available_packages()
    pkg = next(
        (p for p in available if p.from_code == FROM_LANG and p.to_code == TO_LANG),
        None
    )
    if not pkg:
        raise RuntimeError("en→id package not found in Argos index")
    print("Installing model...")
    argostranslate.package.install_from_path(pkg.download())
    print("✓ Model installed")

def get_translator():
    installed = argostranslate.translate.get_installed_languages()
    from_lang = next(l for l in installed if l.code == FROM_LANG)
    to_lang   = next(l for l in installed if l.code == TO_LANG)
    return argostranslate.translate.get_translation_from_codes(FROM_LANG, TO_LANG)

# ── Step 2: Add meaning_id columns if missing ────────────────────────────────

def add_columns(conn):
    cur = conn.cursor()
    for table in ("characters", "words"):
        cols = [r[1] for r in cur.execute(f"PRAGMA table_info({table})").fetchall()]
        if "meaning_id" not in cols:
            cur.execute(f"ALTER TABLE {table} ADD COLUMN meaning_id TEXT NOT NULL DEFAULT ''")
            print(f"✓ Added meaning_id to {table}")
        else:
            print(f"✓ meaning_id already exists in {table}")
    conn.commit()

# ── Step 3: Translate ────────────────────────────────────────────────────────

def translate_table(conn, translator, table, id_col="id"):
    cur = conn.cursor()
    rows = cur.execute(
        f"SELECT {id_col}, meaning FROM {table} WHERE meaning_id = '' AND meaning != ''"
    ).fetchall()

    total = len(rows)
    print(f"\nTranslating {total} rows in {table}...")

    batch_size = 50
    for i, (row_id, meaning) in enumerate(rows):
        translated = translator.translate(meaning)
        cur.execute(
            f"UPDATE {table} SET meaning_id = ? WHERE {id_col} = ?",
            (translated, row_id)
        )
        if (i + 1) % batch_size == 0:
            conn.commit()
            pct = (i + 1) / total * 100
            print(f"  {i+1}/{total} ({pct:.1f}%) — last: {meaning[:40]} → {translated[:40]}")

    conn.commit()
    print(f"✓ Done translating {table}")

# ── Main ─────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    ensure_model()
    translator = get_translator()

    conn = sqlite3.connect(DB_PATH)
    add_columns(conn)
    translate_table(conn, translator, "characters")
    translate_table(conn, translator, "words")
    conn.close()

    print("\n✅ Translation complete. meaning_id populated in cangjie.sqlite")
