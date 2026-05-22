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
- [x] Fix empty meanings in 词汇表 — filled 14 HSK 7 compound phrases missing from CC-CEDICT
- [x] Real stroke order data — 28,364 makemeahanzi SVG strokes for all 3,000 characters, SVGPathParser with correct Y-flip and padding

---

## Content & Learning

- [x] Spaced repetition system (SRS) — SM-2 algorithm, persisted, Today tab entry, auto-add from lessons + manual add from character detail
- [x] Flashcard mode — HSK level picker, flip animation, Again/Got it rating, Today tab entry
- [x] Listening comprehension — hear TTS, pick correct hanzi from 4 options, HSK level filter, Today tab entry
- [x] Daily lesson goals — 10/20/30 cards/day setting, progress bar in Today tab, resets daily
- [x] Radical browser — 214 Kangxi radicals, tap to see matching characters, Library toolbar entry
- [x] Sentence builder — arrange shuffled character tiles into correct order, Today tab entry

---

## Writing / Handwriting

- [x] Stroke order guided practice — real SVG paths, direction arrows, feedback flash, auto-advance, centered rendering
- [x] Compare user drawing to reference — covered by stroke-by-stroke guided practice (reference SVG + user strokes visible simultaneously)

---

## Camera / Scan

- [x] Real-time character detection overlay — hanzi inside bounding box, correct aspect-fill coordinate mapping while scanning
- [x] Scanned character history — persisted list grouped by date, tap to detail, clear button

---

## Localization

- [x] 🇮🇩 Indonesian — UI strings (L.* system) + character/word meanings via Argos Translate, in-app language switcher in Settings

---

## Gamification & Engagement

- [x] Achievements / badges — 15 milestones across streak, characters, writing, cards; Progress tab badge grid + unlock toast
- [x] Daily character of the day (widget) — home screen small/medium/large + lock screen circular/inline/rectangular
- [x] Share progress card — ImageRenderer 3x card with today's character, streak, mastered count, badges; share from Progress tab
- [x] Push notifications — daily study reminder + today's character notification, time picker in Settings
- [x] Daily character notification — bundled with daily reminder, shows character + pinyin
- [ ] Leaderboard — compare streak with friends via GameCenter

---

## Conversational Practice

- [x] Story Mode — AI-powered conversation practice via DeepSeek, 6 scenarios (market, friend, restaurant, directions, tea house, taxi), chat UI with TTS, API key in Settings
- [x] Duplex Conversation — real-time speech recognition (SFSpeechRecognizer zh-CN), character-by-character AI response animation, simultaneous TTS playback
- [x] 仓颉 Floating Button — draggable 仓 button persisted across sessions, opens Cāng Jié AI tutor (legendary inventor persona) from any tab

### LLM — Considered Features

- [ ] Conversation Replay Analysis — after Story Mode, LLM reviews full transcript, scores proficiency, highlights mistakes, suggests phrases user should have used
- [ ] Character Story Generator — given any character, LLM generates a memorable visual story that encodes the meaning and shape (e.g. 森 = three trees)
- [ ] Adaptive Lesson Generator — LLM analyzes SRS weak cards + quiz mistakes and generates a personalized mini-lesson using exactly those characters
- [x] Visual Character Analysis — ✨ button in Scan tab, DeepSeek explains detected text in context (meaning, grammar role, cultural notes)
- [ ] Writing Style Feedback — user writes a paragraph in Chinese, LLM grades it like a teacher (HSK level, grammar errors, naturalness suggestions)
- [ ] Cultural Context Explainer — tap any character/phrase, LLM explains cultural context, when/when not to use it, social implications
- [ ] Debate Practice — LLM presents a statement in Chinese, user argues for/against, LLM pushes back to force productive vocabulary use
- [ ] Tone Correction — record pronunciation, LLM transcribes and explains specifically why tones sound off with tailored tips

---

## Creative Tools

- [x] Wallpaper Generator — Character Grid + Poetry Strip styles, iPhone/MacBook/iPad sizes, pinyin toggle, Save to Photos + Share

---

## Learning Depth

- [x] Etymology notes — 2,781 characters with origin type + description from makemeahanzi, shown in character detail
- [x] "Did You Know" daily fact card — 60 rotating culture/history/language facts in Today tab
- [x] Culture Wiki articles — History of Writing, Four Treasures, Famous Calligraphers, Character Types (六书), Tang Poetry — Wiki now has 12 articles
- [x] Poem of the Day — 20 famous Tang/Song poems, pinyin toggle, stop/speak button, Today tab card
- [x] Poem widget — medium/large (pinyin above each character) + lock screen rectangular/inline
- [x] Did You Know widget — medium/large daily fact widget
- [ ] Character decomposition — break a character into its component parts visually
- [ ] Confusable characters — show visually similar characters (易混淆字)
- [ ] HSK vocabulary test — quiz yourself on a full HSK level's vocabulary
- [ ] Chengyu browser — 4-character idioms (成语) with meaning and usage
- [ ] Stroke count quiz — guess how many strokes a character has

---

## Polish

- [x] Haptic feedback on stroke correct/wrong in practice writing — success/error UINotificationFeedbackGenerator
- [ ] App Store release — screenshots, description, privacy policy

---

## Tech & Infrastructure

- [x] Dark mode — Dynamic color tokens throughout + presentationBackground on all sheets
- [ ] iCloud sync — progress across devices
- [ ] iPad optimized layout
