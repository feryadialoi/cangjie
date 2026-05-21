# Cangjie — Project Instructions for Claude

## What this app is
A Chinese language learning iOS app (Swift/SwiftUI, iOS 26+). Features: character library, camera recognition, handwriting practice, structured lessons with quizzes, wiki reference articles, progress tracking.

---

## Architecture

### Tab structure (ContentView.swift)
5 tabs: Scan (0) · Library (1) · Learn (2) · Write (3) · Progress (4)
- App starts on Library (tag 1) — camera tab lazy-loads only when selected
- Settings is accessible from the Progress tab toolbar (not a tab)

### File layout
```
cangjie/
├── Models.swift                  — ChineseCharacter, Example, StrokeData, UserProgress, TopicProgress
├── ChineseCharacterDatabase.swift — HSK 1-6 singleton, loads on background thread
├── ChineseSpeechSynthesizer.swift — AVSpeechSynthesizer wrapper, lazy-init, bestChineseVoice()
├── ContentView.swift             — TabView root + LearningProgressView
├── CharacterLibraryView.swift    — Library tab
├── HandwritingView.swift         — Write tab
├── CameraRecognitionView.swift   — Scan tab
├── CharacterDetailView.swift     — Sheet: stroke order, examples, practice
├── WikiView.swift                — Wiki articles (7 topics), accessed via Library toolbar
├── TodayView.swift               — Today tab: daily character, quick actions, collections
├── WordDetailView.swift          — Word detail sheet: pinyin, meaning, example sentences
└── Learn/
    ├── LearningTopicModels.swift  — LearningTopic, Lesson, LearningCard, VocabCard, PhraseCard, NumberContextCard, QuizOption, TopicProgress
    ├── LearningTopicDatabase.swift — 21 topics, all content
    ├── LearnHomeView.swift        — Learn tab root, topic grid by category
    ├── TopicDetailView.swift      — Topic detail, lesson list with lock/unlock
    ├── LessonView.swift           — Card player (VocabCardView, PhraseCardView, NumberContextCardView)
    └── QuizView.swift             — Quiz engine with QuizOption model

widget/                           — WidgetKit extension target (bundle: ai.zxl.cangjie.widget)
└── widget.swift                  — DailyHanziWidget: 6 sizes, reads cangjie.sqlite via SQLite3
```

---

## Critical patterns — always follow these

### NavigationView + title
On iOS 26, `.navigationTitle` must be on the direct child of `NavigationView`.
`ScrollView` as direct child does NOT render the title. Always use:
```swift
NavigationView {
    VStack(spacing: 0) {      // ← title goes here
        ScrollView { ... }
    }
    .navigationTitle("Title")
}
```
Or for tabs without NavigationView (Learn, Progress, Write): add a manual `Text("Title").font(.largeTitle).bold()` at the top of the content — do NOT use NavigationView inside a TabView child.

### Singletons — @ObservedObject not @StateObject
```swift
// ✅ Correct
@ObservedObject private var database = ChineseCharacterDatabase.shared

// ❌ Wrong — creates a second instance
@StateObject private var database = ChineseCharacterDatabase.shared
```

### sheet(item:) not sheet(isPresented:) + if let
```swift
// ✅ Correct — guaranteed non-nil on render
.sheet(item: $selectedCharacter) { character in ... }

// ❌ Wrong — blank first render race condition
.sheet(isPresented: $showDetail) { if let c = selected { ... } }
```

### No nested NavigationView in sheets
Sheet content that needs navigation: wrap in ONE NavigationView at the call site, never inside the destination view itself.

### Dictionary init — always safe
```swift
// ✅ Safe
Dictionary(pairs, uniquingKeysWith: { first, _ in first })

// ❌ Crashes on duplicate keys
Dictionary(uniqueKeysWithValues: pairs)
```

---

## Data models

### ChineseCharacter
```swift
character: String        // simplified hanzi
traditional: String?     // nil if same as simplified
pinyin: String
meaning: String
examples: [Example]      // Example has .phrase, .meaning
strokes: [StrokeData]
difficulty: .beginner / .intermediate / .advanced
```

### LearningCard (enum)
```swift
.vocabulary(VocabCard)       // character + image + example sentence
.phrase(PhraseCard)          // full sentence + word breakdown
.numberContext(NumberContextCard) // rule + contrast pairs + examples
```

### NumberContrastPair
```swift
correctUsage: String
correctPinyin: String
correctNote: String
wrongUsage: String
wrongPinyin: String    // ← required for quiz options
wrongNote: String
```

### QuizOption (in QuizView.swift — private)
```swift
text: String
pinyin: String      // empty for meaning-type questions
isCorrect: Bool     // correctness declared in model, never derived by string comparison
```

### LearningTopic
```swift
freeAccess: Bool    // true = all lessons unlocked (Numbers, Greetings, Tech topics)
```

---

## TTS — ChineseSpeechSynthesizer
- Lazy-init: `AVSpeechSynthesizer` and `AVAudioSession` are created on first `speak()` call, not at init
- `bestChineseVoice(for:)` picks: Premium (quality 3) → Enhanced (quality 2) → default
- User should download "Han Premium" voice: iOS Settings → Accessibility → Live Speech → Voices
- Never call `speakPinyin()` in the UI — it reads romanization in English which sounds wrong

---

## Learn feature

### Topic categories (LearningTopicModels.swift)
dailyLife · people · food · travel · commerce · nature · numbers · phrases · tech

### Topics with freeAccess: true (all lessons unlocked)
- `numbers` — 8 lessons
- `greetings` — 6 lessons  
- `tech-computing` — 10 lessons

### Quiz engine (QuizView.swift)
- Vocab/phrase cards → "What does this mean?" (4 meaning choices, no pinyin on options)
- NumberContext cards → "Which usage is correct?" (correct + wrong from same pair + up to 2 wrong distractors from other pairs)
- Auto-pass (score 1.0) when lesson has no quizable cards — calls `onFinish()` directly
- Pass threshold: 80% → marks lesson complete, unlocks next

### isLessonUnlocked signature
```swift
progress.isLessonUnlocked(_ lesson: Lesson, in topic: LearningTopic) -> Bool
```
Always pass the topic — `freeAccess` check lives here.

---

## UI conventions
- All tab root views: plain title `Text(...).font(.largeTitle).bold()` + `padding(.horizontal, 16)` + `padding(.top, 8)` — no NavigationView
- Cards: `RoundedRectangle(cornerRadius: 12/14/16)` + `.shadow(color: .black.opacity(0.05-0.08), radius: 4-6)`
- Buttons: capsule style with topic/category color
- Celebration on quiz pass: `AudioServicesPlaySystemSound(1394)` + `UINotificationFeedbackGenerator().notificationOccurred(.success)`

---

## Deploy commands
```bash
# Build + install + launch on iPhone
xcodebuild -scheme cangjie -destination 'generic/platform=iOS' \
  -derivedDataPath /tmp/cangjie-build -allowProvisioningUpdates build
xcrun devicectl device install app --device 08AF0358-AD1F-5A34-8424-6248EA24EFE3 \
  /tmp/cangjie-build/Build/Products/Debug-iphoneos/cangjie.app
xcrun devicectl device process launch --device 08AF0358-AD1F-5A34-8424-6248EA24EFE3 ai.zxl.cangjie

# Simulator (iPhone 17, id: 375D7F0C-85ED-49D2-BEB4-A0132CC96B30)
xcodebuild -scheme cangjie -destination 'platform=iOS Simulator,id=375D7F0C-85ED-49D2-BEB4-A0132CC96B30' \
  -derivedDataPath /tmp/cangjie-build build
xcrun simctl install 375D7F0C-85ED-49D2-BEB4-A0132CC96B30 \
  /tmp/cangjie-build/Build/Products/Debug-iphonesimulator/cangjie.app
xcrun simctl launch --terminate-running-process 375D7F0C-85ED-49D2-BEB4-A0132CC96B30 ai.zxl.cangjie
```
Bundle ID: `ai.zxl.cangjie` · Widget bundle ID: `ai.zxl.cangjie.widget` · Dev team: `ZZUBT8L2U7` · Device ID: `08AF0358-AD1F-5A34-8424-6248EA24EFE3`

## Widget — DailyHanziWidget
- Target: `widgetExtension` in Xcode
- Reads `cangjie.sqlite` directly via SQLite3 (no GRDB dependency — widget has its own bundle)
- `cangjie.sqlite` must be added to the `widgetExtension` target membership in Xcode
- `libsqlite3.tbd` must be linked in widgetExtension Build Phases → Link Binary With Libraries
- Daily character: deterministic per day (`dayOfEra % totalChars`), refreshes at midnight
- Supported families: systemSmall, systemMedium, systemLarge, accessoryCircular, accessoryInline, accessoryRectangular
