//
//  Localization.swift
//  cangjie
//
//  Simple in-app localization helper.
//  Usage: Text(L.todayCharacter) or L.string("Done")
//

import Foundation

struct L {
    static var lang: String {
        UserDefaults.standard.string(forKey: "appLanguage") ?? "en"
    }

    private static func t(_ en: String, _ id: String) -> String {
        lang == "id" ? id : en
    }

    // MARK: - Common
    static var done: String          { t("Done", "Selesai") }
    static var cancel: String        { t("Cancel", "Batal") }
    static var exit: String          { t("Exit", "Keluar") }
    static var skip: String          { t("Skip", "Lewati") }
    static var check: String         { t("Check", "Periksa") }
    static var next: String          { t("Next →", "Berikut →") }
    static var again: String         { t("Again", "Ulangi") }
    static var show: String          { t("Show", "Tampilkan") }
    static var hide: String          { t("Hide", "Sembunyikan") }
    static var search: String        { t("Search", "Cari") }
    static var loading: String       { t("Loading…", "Memuat…") }
    static var characters: String    { t("characters", "karakter") }
    static var words: String         { t("Words", "Kata") }
    static var strokes: String       { t("strokes", "goresan") }
    static var all: String           { t("ALL", "SEMUA") }
    static var correct: String       { t("Correct!", "Benar!") }
    static var correctAnswer: String { t("Correct answer:", "Jawaban benar:") }
    static var sessionComplete: String { t("Session complete", "Sesi selesai") }
    static var of: String            { t("of", "dari") }

    // MARK: - Tabs
    static var tabToday: String    { t("Today", "Hari Ini") }
    static var tabScan: String     { t("Scan", "Pindai") }
    static var tabLibrary: String  { t("Library", "Perpustakaan") }
    static var tabLearn: String    { t("Learn", "Belajar") }
    static var tabProgress: String { t("Progress", "Kemajuan") }

    // MARK: - Today tab
    static var tagline: String          { t("A dictionary that listens, watches, and writes back.", "Kamus yang mendengar, melihat, dan menulis balik.") }
    static var dailyGoal: String        { t("Daily goal", "Target harian") }
    static var goalComplete: String     { t("Complete ✓", "Selesai ✓") }
    static var todayCharacter: String   { t("TODAY'S CHARACTER", "KARAKTER HARI INI") }
    static var readFullEntry: String    { t("Read full entry →", "Baca entri lengkap →") }
    static var reviewDueCards: String   { t("Review due cards", "Ulang kartu jatuh tempo") }
    static var cardsReady: String       { t("cards ready for review", "kartu siap diulang") }
    static var cardReady: String        { t("card ready for review", "kartu siap diulang") }
    static var flashcardDrill: String   { t("Flashcard drill", "Latihan kartu flash") }
    static var flashcardSub: String     { t("Quick drill by HSK level", "Latihan cepat per level HSK") }
    static var listeningDrill: String   { t("Listening drill", "Latihan menyimak") }
    static var listeningSub: String     { t("Hear the word, find the character", "Dengar kata, temukan karakternya") }
    static var sentenceBuilder: String  { t("Sentence builder", "Pembuat kalimat") }
    static var sentenceSub: String      { t("Arrange tiles into sentences", "Susun kartu menjadi kalimat") }
    static var scanHanzi: String        { t("Scan a hanzi", "Pindai hanzi") }
    static var useCamera: String        { t("Use the camera", "Gunakan kamera") }
    static var practice: String         { t("Practice", "Latihan") }
    static var traceToday: String       { t("Trace today's", "Telusuri hari ini") }
    static var recentlyStudied: String  { t("Recently Studied", "Baru Dipelajari") }
    static var collections: String      { t("Collections", "Koleksi") }
    static var didYouKnow: String       { t("DID YOU KNOW", "TAHUKAH ANDA") }

    // MARK: - Library
    static var libraryTitle: String     { t("Library", "Perpustakaan") }
    static var characterTab: String     { t("Characters", "Karakter") }
    static var wordTab: String          { t("Words", "Kata") }
    static var searchPlaceholder: String { t("Search hanzi, pinyin, or meaning…", "Cari hanzi, pinyin, atau arti…") }

    // MARK: - Character detail
    static var traditional: String      { t("TRADITIONAL", "TRADISIONAL") }
    static var radical: String          { t("RADICAL", "RADIKAL") }
    static var pronounce: String        { t("Pronounce", "Ucapkan") }
    static var addToReview: String      { t("Add to Review", "Tambah ke Ulasan") }
    static var inReview: String         { t("In Review", "Dalam Ulasan") }
    static var strokeOrder: String      { t("Stroke Order", "Urutan Goresan") }
    static var practiceWriting: String  { t("Practice writing", "Latihan menulis") }
    static var practiceWritingSub: String { t("Trace on the grid · earn mastery", "Telusuri kotak · raih keahlian") }
    static var inCompound: String       { t("In Compound", "Dalam Kata Majemuk") }
    static var etymology: String        { t("Etymology", "Etimologi") }

    // MARK: - Handwriting / Practice writing
    static var writeTitle: String       { t("Write", "Tulis") }
    static var clearStroke: String      { t("Clear Stroke", "Hapus Goresan") }
    static var skipStroke: String       { t("Skip Stroke", "Lewati Goresan") }
    static var finish: String           { t("Finish", "Selesai") }

    // MARK: - Flashcards
    static var flashcardsTitle: String  { t("Flashcards", "Kartu Flash") }
    static var chooseLevelDrill: String { t("Choose an HSK level to drill", "Pilih level HSK untuk berlatih") }
    static var allLevels: String        { t("All Levels", "Semua Level") }
    static var startDrill: String       { t("Start Drill", "Mulai Latihan") }
    static var tapToReveal: String      { t("Tap to reveal", "Ketuk untuk ungkap") }
    static var deckComplete: String     { t("Deck complete", "Dek selesai") }
    static var known: String            { t("known", "diketahui") }
    static var gotIt: String            { t("Got it", "Mengerti") }

    // MARK: - Listening
    static var listeningTitle: String   { t("Listening", "Menyimak") }
    static var hearFindChar: String     { t("Hear the word — find the character", "Dengar kata — temukan karakternya") }
    static var startListening: String   { t("Start Listening", "Mulai Menyimak") }
    static var whichCharHeard: String   { t("Which character did you hear?", "Karakter mana yang Anda dengar?") }
    static var tapHearAgain: String     { t("Tap to hear again", "Ketuk untuk dengar lagi") }
    static var recalled: String         { t("recalled correctly", "diingat dengan benar") }

    // MARK: - Sentence builder
    static var buildThisSentence: String  { t("Build this sentence", "Susun kalimat ini") }
    static var yourAnswer: String         { t("Your answer", "Jawaban Anda") }
    static var tapTilesBuild: String      { t("Tap tiles below to build the sentence", "Ketuk kartu di bawah untuk menyusun kalimat") }
    static var availableTiles: String     { t("Available tiles", "Kartu tersedia") }
    static var showPinyin: String         { t("Show pinyin", "Tampilkan pinyin") }
    static var hidePinyin: String         { t("Hide pinyin", "Sembunyikan pinyin") }

    // MARK: - SRS Review
    static var howWellRecall: String    { t("How well did you recall?", "Seberapa baik Anda ingat?") }
    static var hard: String             { t("Hard", "Sulit") }
    static var good: String             { t("Good", "Baik") }
    static var easy: String             { t("Easy", "Mudah") }

    // MARK: - Scan
    static var scanHistory: String      { t("Scan History", "Riwayat Pindai") }
    static var noScanHistory: String    { t("No scan history yet", "Belum ada riwayat pindai") }
    static var scanHistoryHint: String  { t("Scan characters with the camera to build your history.", "Pindai karakter dengan kamera untuk membangun riwayat Anda.") }
    static var today: String            { t("Today", "Hari Ini") }
    static var yesterday: String        { t("Yesterday", "Kemarin") }
    static var clear: String            { t("Clear", "Hapus") }
    static var clearHistory: String     { t("Clear History", "Hapus Riwayat") }
    static var clearHistoryMsg: String  { t("This will permanently delete all scan history.", "Ini akan menghapus semua riwayat pindai secara permanen.") }

    // MARK: - Settings
    static var settingsTitle: String    { t("Settings", "Pengaturan") }
    static var speechSection: String    { t("Speech", "Ucapan") }
    static var speechRate: String       { t("Speech Rate", "Kecepatan Ucapan") }
    static var testVoice: String        { t("Test Voice", "Tes Suara") }
    static var languageSection: String  { t("Language", "Bahasa") }
    static var meaningLanguage: String  { t("Meaning Language", "Bahasa Arti") }
    static var english: String          { t("English", "Inggris") }
    static var indonesian: String       { t("Indonesian", "Indonesia") }
    static var learningSection: String  { t("Learning", "Pembelajaran") }
    static var dailyGoalSetting: String { t("Daily Goal", "Target Harian") }
    static var dataSection: String      { t("Data", "Data") }
    static var resetProgress: String    { t("Reset All Progress", "Atur Ulang Semua Kemajuan") }
    static var resetAlert: String       { t("Reset Progress", "Atur Ulang Kemajuan") }
    static var resetMsg: String         { t("This will permanently delete all your learning progress and review cards. This cannot be undone.", "Ini akan menghapus semua kemajuan belajar dan kartu ulasan Anda secara permanen. Tindakan ini tidak dapat dibatalkan.") }
    static var aboutSection: String     { t("About", "Tentang") }
    static var version: String          { t("Version", "Versi") }

    // MARK: - Radical browser
    static var radicalBrowser: String   { t("Radicals", "Radikal") }
    static var browseRadicals: String   { t("Browse characters by radical", "Telusuri karakter berdasarkan radikal") }
    static var buildingIndex: String    { t("Building radical index…", "Membangun indeks radikal…") }
    static var radicalSearch: String    { t("Radical or meaning", "Radikal atau arti") }

    // MARK: - Learn
    static var learnTitle: String       { t("Learn", "Belajar") }
    static var continueLearning: String { t("Continue Learning", "Lanjutkan Belajar") }

    // MARK: - Wiki
    static var wikiTitle: String        { t("Wiki", "Wiki") }
    static var wikiSubtitle: String     { t("Reference articles on Chinese language", "Artikel referensi tentang bahasa Mandarin") }

    // MARK: - Progress
    static var progressTitle: String    { t("Progress", "Kemajuan") }
    static var learned: String          { t("LEARNED", "DIPELAJARI") }
    static var total: String            { t("TOTAL", "TOTAL") }
    static var complete: String         { t("COMPLETE", "SELESAI") }
    static var streak: String           { t("STREAK", "STREAK") }
    static var days: String             { t("DAYS", "HARI") }
    static var startLearning: String    { t("Start learning to begin your streak!", "Mulai belajar untuk memulai streak Anda!") }
    static var progressByDifficulty: String { t("Progress by Difficulty", "Kemajuan per Kesulitan") }
    static var recentActivity: String   { t("Recent Activity", "Aktivitas Terbaru") }
    static var noRecentActivity: String { t("No Recent Activity", "Tidak Ada Aktivitas Terbaru") }
    static var startPracticing: String  { t("Start practicing to see your activity here!", "Mulai berlatih untuk melihat aktivitas Anda di sini!") }
    static var attempts: String         { t("attempts", "percobaan") }
}
