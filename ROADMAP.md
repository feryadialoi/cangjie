# Cangjie — Development Roadmap

## Completed

- [x] HSK 1/2/3 character library (~320 characters)
- [x] Simplified + Traditional display
- [x] Camera recognition (AVFoundation + Vision)
- [x] Handwriting canvas with finger input (PKCanvasView)
- [x] Stroke order visualization (CoreText glyph paths)
- [x] Character detail: stroke order animation, examples with pinyin + meaning + voice
- [x] Learn tab: 21 topics, 9 categories, vocab/phrase/number context cards
- [x] Quiz engine with proper QuizOption model (isCorrect flag)
- [x] Celebration sound + haptic on quiz pass
- [x] Free-access lessons: Numbers (8), Greetings (6), Tech & Computing (10)
- [x] Wiki: 7 reference articles with stroke illustrations and TTS
- [x] Han Premium voice support (bestChineseVoice() auto-selects)
- [x] Custom app icon (仓 — Cāng Jié)
- [x] Settings: speech rate, test voice, reset progress
- [x] Authoritative HSK 2021 database — rebuilt from official sources (ivankra/hsk30 + CC-CEDICT)
  - 字表: 1,800 characters (300 per HSK level, HSK1–6)
  - 词汇表: 5,354 words (official HSK 2021 word list)
  - 8,905 examples derived from 词汇表
  - Pinyin with correct tone marks
- [x] Library: 字表 / 词汇表 segmented control with HSK filter chips

---

- [x] Editorial paper-tones design system (DesignSystem.swift) — warm paper + ink + vermillion
- [x] Noto Serif SC bundled font — Song-style brush hanzi across all views
- [x] Today tab — newspaper masthead, daily character, quick actions, collections
- [x] Library redesign — 字表/词汇表 segmented, dictionary-style list rows
- [x] Character detail redesign — crosshair grid hero, fact strip, ghost buttons
- [x] Word detail sheet — hero word, example sentences with pinyin, constituent chars
- [x] Learn redesign — paper background, hairline cards, vermillion CTAs
- [x] Wiki + Settings redesign — paper palette throughout

## Next — High Priority

- [ ] Word detail sheet — tap a word in 词汇表 → show pinyin, meaning, constituent characters
- [ ] Fix empty meanings in 词汇表 — CC-CEDICT covers single chars well but misses many multi-char words; need a better meaning source for words
- [ ] Real stroke order data — current CoreText subpaths are approximate, not calligraphic stroke order

---

## Content & Learning

- [ ] Spaced repetition system (SRS) — resurface weak characters automatically
- [ ] Flashcard mode — quick drill on characters or words
- [ ] Listening comprehension — hear a phrase, pick the meaning
- [ ] Daily lesson goals (5 / 10 / 15 min per day)
- [ ] Radical browser — explore characters grouped by 部首
- [ ] Sentence builder — combine learned words into sentences

---

## Writing / Handwriting

- [ ] Stroke order guided practice — draw stroke by stroke with real-time feedback
- [ ] Compare user drawing to reference character shape

---

## Camera / Scan

- [ ] Real-time character detection overlay while scanning
- [ ] Scanned character history

---

## Localization

- [ ] 🇮🇩 Indonesian — priority (UI strings only, character meanings stay in English)
- [ ] 🇲🇾 Malay — low extra effort after Indonesian

---

## Gamification

- [ ] Achievements / badges
- [x] Daily character of the day (widget) — home screen small/medium/large + lock screen circular/inline/rectangular
- [ ] Share progress card

---

## Tech & Infrastructure

- [ ] Dark mode — design tokens already defined in DesignSystem.swift (CJ.dk palette from Claude Design)
- [ ] iCloud sync — progress across devices
- [ ] iPad optimized layout
- [ ] Azure Neural TTS (`zh-CN-XiaoxiaoNeural`) — better tone accuracy than AVSpeechSynthesizer
