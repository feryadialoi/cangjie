#!/usr/bin/env python3
"""
Seed tool for cangjie.sqlite
Run: python3 Tools/seed_database.py

Sources (authoritative, official HSK 2021 standard):
  - 字表 (Character list): github.com/ivankra/hsk30 — hsk30-chars.csv
  - 词汇表 (Word/Vocab list): github.com/ivankra/hsk30 — hsk30.csv
  - CC-CEDICT: mdbg.net — pinyin + meaning for characters (字表 has no pinyin)

Strategy:
  - 字表  → characters table (HSK1-6, 300 chars per level = 1800 total)
  - 词汇表 → words table (HSK1-6, 5456 words)
  - 词汇表 words → examples table (linked to constituent chars in characters table)
  - CC-CEDICT → pinyin + meaning per character (字表 only has hanzi + level + traditional)
"""

import sqlite3
import hashlib
import unicodedata
import uuid as _uuid
import os
import re
import subprocess
import gzip
import csv
import io

OUTPUT_PATH = os.path.join(os.path.dirname(__file__), "../cangjie/cangjie.sqlite")

CHARS_URL  = "https://raw.githubusercontent.com/ivankra/hsk30/master/hsk30-chars.csv"
WORDS_URL  = "https://raw.githubusercontent.com/ivankra/hsk30/master/hsk30.csv"
CEDICT_URL = "https://www.mdbg.net/chinese/export/cedict/cedict_1_0_ts_utf-8_mdbg.txt.gz"
PRIMATA_URLS = {
    i: f"https://raw.githubusercontent.com/Primata/new-hsk-words-2021/master/complete{i}.txt"
    for i in range(1, 7)
}

CHARS_CACHE   = "/tmp/hsk30_chars.csv"
WORDS_CACHE   = "/tmp/hsk30_words.csv"
CEDICT_CACHE  = "/tmp/cedict.txt.gz"
PRIMATA_CACHE = {i: f"/tmp/hsk{i}.txt" for i in range(1, 7)}

SENTENCES_URLS = {
    1: "https://raw.githubusercontent.com/RayanAliPachisa/ExampleSentencesForChineseWordsJson/main/HSK1.json",
    2: "https://raw.githubusercontent.com/RayanAliPachisa/ExampleSentencesForChineseWordsJson/main/HSK2..json",
    3: "https://raw.githubusercontent.com/RayanAliPachisa/ExampleSentencesForChineseWordsJson/main/HSK3.json",
    4: "https://raw.githubusercontent.com/RayanAliPachisa/ExampleSentencesForChineseWordsJson/main/HSK4.json",
    5: "https://raw.githubusercontent.com/RayanAliPachisa/ExampleSentencesForChineseWordsJson/main/HSK5.json",
}
SENTENCES_CACHE = {i: f"/tmp/hsk{i}_sentences.json" for i in range(1, 6)}


# ── IDs ───────────────────────────────────────────────────────────────────────

def character_id(hanzi: str) -> str:
    """Deterministic UUID v5 — matches UUID.characterID(for:) in Swift."""
    digest = hashlib.sha256(("cangjie.character." + hanzi).encode()).digest()
    b = bytearray(digest[:16])
    b[6] = (b[6] & 0x0F) | 0x50
    b[8] = (b[8] & 0x3F) | 0x80
    return (f"{b[0]:02x}{b[1]:02x}{b[2]:02x}{b[3]:02x}-"
            f"{b[4]:02x}{b[5]:02x}-{b[6]:02x}{b[7]:02x}-"
            f"{b[8]:02x}{b[9]:02x}-"
            f"{b[10]:02x}{b[11]:02x}{b[12]:02x}{b[13]:02x}{b[14]:02x}{b[15]:02x}")

def new_id() -> str:
    return str(_uuid.uuid4())


# ── Pinyin ────────────────────────────────────────────────────────────────────

# CC-CEDICT uses numeric tones: "ni3 hao3" → convert to tone marks: "nǐ hǎo"
_TONE_MAP = {
    "a": ["ā","á","ǎ","à","a"], "e": ["ē","é","ě","è","e"],
    "i": ["ī","í","ǐ","ì","i"], "o": ["ō","ó","ǒ","ò","o"],
    "u": ["ū","ú","ǔ","ù","u"], "ü": ["ǖ","ǘ","ǚ","ǜ","ü"],
}

def _apply_tone(syllable: str, tone: int) -> str:
    if tone == 5:
        return syllable
    syllable = syllable.replace("u:", "ü").replace("v", "ü")
    for ch in ["a", "e"]:
        if ch in syllable:
            return syllable.replace(ch, _TONE_MAP[ch][tone - 1], 1)
    if "ou" in syllable:
        return syllable.replace("o", _TONE_MAP["o"][tone - 1], 1)
    for ch in reversed(syllable):
        if ch in _TONE_MAP:
            idx = syllable.rfind(ch)
            return syllable[:idx] + _TONE_MAP[ch][tone - 1] + syllable[idx+1:]
    return syllable

def numeric_to_tone_marks(pinyin: str) -> str:
    """Convert "ni3 hao3" → "nǐ hǎo". Leaves already-marked pinyin unchanged."""
    parts = []
    for syllable in pinyin.strip().split():
        if syllable and syllable[-1].isdigit():
            tone = int(syllable[-1])
            parts.append(_apply_tone(syllable[:-1], tone))
        else:
            parts.append(syllable)
    return " ".join(parts)

def strip_tones(pinyin: str) -> str:
    nfkd = unicodedata.normalize("NFKD", pinyin)
    return "".join(c for c in nfkd if not unicodedata.combining(c)).lower()


# ── Difficulty mapping ────────────────────────────────────────────────────────

def difficulty(hsk_level: int) -> str:
    if hsk_level <= 3:
        return "Beginner"
    if hsk_level <= 4:
        return "Intermediate"
    if hsk_level <= 6:
        return "Advanced"
    return "Master"


# ── Schema ────────────────────────────────────────────────────────────────────

SCHEMA = """
CREATE TABLE IF NOT EXISTS characters (
    id           TEXT NOT NULL PRIMARY KEY,
    character    TEXT NOT NULL UNIQUE,
    traditional  TEXT,
    pinyin       TEXT NOT NULL,
    pinyin_plain TEXT NOT NULL DEFAULT '',
    meaning      TEXT NOT NULL,
    difficulty   TEXT NOT NULL,
    hsk_level    INTEGER NOT NULL DEFAULT 0,
    stroke_count INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS characters_difficulty ON characters(difficulty);

CREATE VIRTUAL TABLE IF NOT EXISTS characters_fts USING fts5(
    character,
    traditional,
    pinyin,
    meaning,
    content='characters',
    content_rowid='rowid',
    tokenize='trigram'
);

CREATE TRIGGER IF NOT EXISTS characters_ai AFTER INSERT ON characters BEGIN
    INSERT INTO characters_fts(rowid, character, traditional, pinyin, meaning)
    VALUES (new.rowid, new.character, new.traditional, new.pinyin, new.meaning);
END;

CREATE TABLE IF NOT EXISTS strokes (
    id           TEXT NOT NULL PRIMARY KEY,
    character_id TEXT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
    stroke_order INTEGER NOT NULL,
    path         TEXT NOT NULL,
    stroke_type  TEXT NOT NULL,
    UNIQUE(character_id, stroke_order)
);
CREATE INDEX IF NOT EXISTS strokes_character_id ON strokes(character_id);

CREATE TABLE IF NOT EXISTS examples (
    id           TEXT NOT NULL PRIMARY KEY,
    character_id TEXT NOT NULL REFERENCES characters(id) ON DELETE CASCADE,
    sort_order   INTEGER NOT NULL DEFAULT 0,
    phrase       TEXT NOT NULL,
    meaning      TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS examples_character_id ON examples(character_id);

CREATE TABLE IF NOT EXISTS words (
    id           TEXT NOT NULL PRIMARY KEY,
    word         TEXT NOT NULL UNIQUE,
    traditional  TEXT,
    pinyin       TEXT NOT NULL,
    pinyin_plain TEXT NOT NULL DEFAULT '',
    meaning      TEXT NOT NULL,
    difficulty   TEXT NOT NULL,
    hsk_level    INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX IF NOT EXISTS words_hsk_level ON words(hsk_level);

CREATE TABLE IF NOT EXISTS sentences (
    id        TEXT NOT NULL PRIMARY KEY,
    word_id   TEXT NOT NULL REFERENCES words(id) ON DELETE CASCADE,
    sort_order INTEGER NOT NULL DEFAULT 0,
    chinese   TEXT NOT NULL,
    english   TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS sentences_word_id ON sentences(word_id);
"""


# ── Fetch helpers ─────────────────────────────────────────────────────────────

def fetch_file(url: str, cache_path: str) -> str:
    if not os.path.exists(cache_path):
        print(f"  Downloading {url} ...")
        subprocess.run(["curl", "-fsSL", url, "-o", cache_path], check=True)
    with open(cache_path, "r", encoding="utf-8") as f:
        return f.read()

def fetch_cedict() -> dict:
    """Returns dict: simplified → (traditional, pinyin_with_marks, meaning)."""
    if not os.path.exists(CEDICT_CACHE):
        print("  Downloading CC-CEDICT...")
        subprocess.run(["curl", "-fsSL", CEDICT_URL, "-o", CEDICT_CACHE], check=True)
    print("  Parsing CC-CEDICT...")
    result = {}
    with gzip.open(CEDICT_CACHE, "rt", encoding="utf-8") as f:
        for line in f:
            if line.startswith("#"):
                continue
            m = re.match(r"^(\S+)\s+(\S+)\s+\[([^\]]+)\]\s+/(.+)/$", line.strip())
            if not m:
                continue
            trad, simp, pinyin_raw, defs = m.groups()
            if simp in result:
                continue  # keep first (most common) entry
            pinyin = numeric_to_tone_marks(pinyin_raw)
            meaning = defs.split("/")[0].strip()
            traditional = trad if trad != simp else None
            result[simp] = (traditional, pinyin, meaning)
    print(f"  CC-CEDICT: {len(result)} entries")
    return result

def fetch_sentences() -> dict:
    """Returns dict: word → [(chinese, english), ...] — max 3 sentences per word."""
    import json
    result = {}
    for level, url in SENTENCES_URLS.items():
        text = fetch_file(url, SENTENCES_CACHE[level])
        data = json.loads(text)
        for entry in data:
            word = entry["word"].replace(" ", "").strip()
            cn_list = entry.get("cn_sentences", [])
            en_list = entry.get("en_sentences", [])
            pairs = []
            for cn, en in zip(cn_list, en_list):
                cn_clean = cn.replace(" ", "").strip()
                en_clean = en.strip()
                if cn_clean and en_clean:
                    pairs.append((cn_clean, en_clean))
            if pairs and word not in result:
                result[word] = pairs[:3]  # max 3 per word
    total = sum(len(v) for v in result.values())
    print(f"  Sentences: {len(result)} words, {total} sentence pairs")
    return result

def fetch_primata_meanings() -> dict:
    """Returns dict: hanzi → meaning from Primata HSK word list (all levels)."""
    result = {}
    for level, url in PRIMATA_URLS.items():
        text = fetch_file(url, PRIMATA_CACHE[level])
        for row in csv.DictReader(io.StringIO(text)):
            hanzi = row["hanzi"].strip()
            meaning = row["translation"].strip()
            if hanzi and meaning and hanzi not in result:
                result[hanzi] = meaning
    print(f"  Primata meanings: {len(result)} entries")
    return result

def fetch_chars() -> list:
    """Returns list of (hanzi, traditional, hsk_level) from 字表, HSK1-9."""
    text = fetch_file(CHARS_URL, CHARS_CACHE)
    rows = list(csv.DictReader(io.StringIO(text)))
    result = []
    for r in rows:
        level_str = r["Level"].strip()
        if level_str not in {"1","2","3","4","5","6","7-9"}:
            continue
        hanzi = r["Hanzi"].strip()
        trad_raw = r["Traditional"].strip()
        traditional = trad_raw.split("/")[0] if trad_raw and trad_raw != hanzi else None
        level = 7 if level_str == "7-9" else int(level_str)
        result.append((hanzi, traditional, level))
    return result

def fetch_words() -> list:
    """Returns list of (simplified, traditional, pinyin, meaning, hsk_level) from 词汇表, HSK1-9."""
    text = fetch_file(WORDS_URL, WORDS_CACHE)
    rows = list(csv.DictReader(io.StringIO(text)))
    result = []
    seen = set()
    for r in rows:
        level_str = r["Level"].strip()
        if level_str not in {"1","2","3","4","5","6","7-9"}:
            continue
        # Simplified may have pipe variants like 爸爸|爸 — take first
        simp_raw = r["Simplified"].strip()
        simp = simp_raw.split("|")[0]
        if simp in seen:
            continue
        seen.add(simp)
        trad_raw = r["Traditional"].strip()
        trad = trad_raw.split("|")[0] if trad_raw and trad_raw != simp_raw else None
        # Pinyin may also have pipe variants
        pinyin = r["Pinyin"].strip().split("|")[0]
        level = 7 if level_str == "7-9" else int(level_str)
        result.append((simp, trad, pinyin, level))
    return result


# ── Seed ──────────────────────────────────────────────────────────────────────

def seed():
    print(f"\nOutput: {OUTPUT_PATH}")

    if os.path.exists(OUTPUT_PATH):
        os.remove(OUTPUT_PATH)
        print("Removed existing database.")

    print("\nFetching data sources...")
    cedict    = fetch_cedict()
    primata   = fetch_primata_meanings()
    sentences = fetch_sentences()
    chars     = fetch_chars()
    words     = fetch_words()

    print(f"\n  字表:  {len(chars)} characters (HSK1-6)")
    print(f"  词汇表: {len(words)} words (HSK1-6)")

    print("\nBuilding database...")
    con = sqlite3.connect(OUTPUT_PATH)
    con.executescript(SCHEMA)

    # ── 字表 → characters table ───────────────────────────────────────────────
    inserted_chars: set = set()
    chars_inserted = 0
    chars_missing_cedict = []

    for hanzi, traditional, level in chars:
        cedict_entry = cedict.get(hanzi)
        if not cedict_entry:
            chars_missing_cedict.append(hanzi)
            # Fall back: no pinyin/meaning, skip
            continue

        _, pinyin, meaning = cedict_entry
        # 字表 traditional takes priority over CEDICT (more authoritative for HSK)
        trad = traditional if traditional else cedict_entry[0]

        cid = character_id(hanzi)
        con.execute(
            "INSERT INTO characters "
            "(id, character, traditional, pinyin, pinyin_plain, meaning, difficulty, hsk_level) "
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
            (cid, hanzi, trad, pinyin, strip_tones(pinyin),
             meaning, difficulty(level), level)
        )
        inserted_chars.add(hanzi)
        chars_inserted += 1

    con.commit()
    print(f"  Characters inserted: {chars_inserted}")
    if chars_missing_cedict:
        print(f"  Skipped (no CEDICT entry): {len(chars_missing_cedict)} — {chars_missing_cedict[:10]}")

    # ── 词汇表 → words table + examples table ────────────────────────────────
    words_inserted = 0
    examples_inserted = 0
    sort_counters: dict = {}
    seen_examples: set = set()

    for simp, trad, pinyin, level in words:
        # Meaning priority: CC-CEDICT → Primata → CC-CEDICT base char → empty
        cedict_entry = cedict.get(simp)
        meaning = cedict_entry[2] if cedict_entry else primata.get(simp, "")
        if not meaning:
            # Strip parentheticals/numbers (e.g. "面1" → "面", "第（第二）" → "第")
            base = re.split(r"[（(1-9]", simp)[0].strip()
            base_entry = cedict.get(base)
            if base_entry:
                meaning = base_entry[2]
        # Traditional: use 词汇表 value first, fall back to CEDICT
        if not trad and cedict_entry:
            trad = cedict_entry[0]

        word_id = new_id()
        con.execute(
            "INSERT OR IGNORE INTO words "
            "(id, word, traditional, pinyin, pinyin_plain, meaning, difficulty, hsk_level) "
            "VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
            (word_id, simp, trad, pinyin, strip_tones(pinyin),
             meaning, difficulty(level), level)
        )
        words_inserted += 1

        # Insert sentences for this word
        for sort_order, (cn, en) in enumerate(sentences.get(simp, [])):
            con.execute(
                "INSERT INTO sentences (id, word_id, sort_order, chinese, english) "
                "VALUES (?, ?, ?, ?, ?)",
                (new_id(), word_id, sort_order, cn, en)
            )

        # Link word as example for each constituent char already in DB
        if len(simp) >= 2:
            for ch in simp:
                if ch not in inserted_chars:
                    continue
                cid = character_id(ch)
                key = (cid, simp)
                if key in seen_examples:
                    continue
                seen_examples.add(key)
                sort_order = sort_counters.get(cid, 0)
                sort_counters[cid] = sort_order + 1
                con.execute(
                    "INSERT INTO examples (id, character_id, sort_order, phrase, meaning) "
                    "VALUES (?, ?, ?, ?, ?)",
                    (new_id(), cid, sort_order, simp, meaning)
                )
                examples_inserted += 1

    con.commit()
    print(f"  Words inserted:      {words_inserted}")
    print(f"  Examples inserted:   {examples_inserted}")

    # ── Stats ─────────────────────────────────────────────────────────────────
    print("\nFinal counts:")
    for level in list(range(1, 7)) + [7]:
        c = con.execute("SELECT COUNT(*) FROM characters WHERE hsk_level=?", (level,)).fetchone()[0]
        w = con.execute("SELECT COUNT(*) FROM words WHERE hsk_level=?", (level,)).fetchone()[0]
        label = "HSK7-9" if level == 7 else f"HSK{level}"
        print(f"  {label}: {c} chars  |  {w} words")
    total_c = con.execute("SELECT COUNT(*) FROM characters").fetchone()[0]
    total_w = con.execute("SELECT COUNT(*) FROM words").fetchone()[0]
    total_e = con.execute("SELECT COUNT(*) FROM examples").fetchone()[0]
    total_s = con.execute("SELECT COUNT(*) FROM sentences").fetchone()[0]
    print(f"  Total characters: {total_c}")
    print(f"  Total words:      {total_w}")
    print(f"  Total examples:   {total_e}")
    print(f"  Total sentences:  {total_s}")

    con.close()
    print("\nDone.")


if __name__ == "__main__":
    seed()
