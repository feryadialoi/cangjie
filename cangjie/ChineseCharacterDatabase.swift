//
//  ChineseCharacterDatabase.swift
//  cangjie
//

import Foundation
import SwiftUI
import Combine
import GRDB

class ChineseCharacterDatabase: ObservableObject {
    static let shared = ChineseCharacterDatabase()

    @Published var characters: [ChineseCharacter] = []
    @Published var words: [ChineseWord] = []
    @Published var isLoading = true
    private var characterLookup: [String: ChineseCharacter] = [:]

    private let db = AppDatabase.shared.queue

    private init() {
        load()
        // Reload when in-app language changes
        NotificationCenter.default.addObserver(
            forName: UserDefaults.didChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            let lang = UserDefaults.standard.string(forKey: "appLanguage") ?? "en"
            if lang != (self?.currentLanguage ?? "en") {
                self?.currentLanguage = lang
                self?.load()
            }
        }
    }

    private var currentLanguage: String = UserDefaults.standard.string(forKey: "appLanguage") ?? "en"

    func load() {
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            // Phase 1: first 500 chars for fast first paint
            let page1 = self.fetchCharacters(limit: 500, offset: 0)
            let lookup1 = Dictionary(page1.map { ($0.character, $0) }, uniquingKeysWith: { f, _ in f })
            DispatchQueue.main.async {
                self.characters = page1
                self.characterLookup = lookup1
                self.isLoading = false
            }
            // Phase 2: load remaining characters + all words
            let page2 = self.fetchCharacters(limit: 9999, offset: 500)
            let allWords = self.fetchWords()
            let all = page1 + page2
            let lookup2 = Dictionary(all.map { ($0.character, $0) }, uniquingKeysWith: { f, _ in f })
            DispatchQueue.main.async {
                self.characters = all
                self.characterLookup = lookup2
                self.words = allWords
            }
        }
    }

    // MARK: - Public API (identical to previous implementation)

    func findCharacter(_ char: String) -> ChineseCharacter? {
        if let hit = characterLookup[char] { return hit }
        return fetchSingleCharacter(char)
    }

    func searchCharacters(by query: String) -> [ChineseCharacter] {
        guard !query.isEmpty else { return characters }
        return fetchSearch(query: query)
    }

    func searchWords(by query: String) -> [ChineseWord] {
        guard !query.isEmpty else { return words }
        let q = query.lowercased()
        let qPlain = q.folding(options: .diacriticInsensitive, locale: .current)
        let like = "%\(q)%"
        let likePlain = "%\(qPlain)%"
        let records = (try? db.read { db in
            try WordRecord
                .filter(
                    WordRecord.Columns.word.like(like) ||
                    WordRecord.Columns.pinyin.like(like) ||
                    Column("pinyin_plain").like(likePlain) ||
                    WordRecord.Columns.meaning.like(like)
                )
                .fetchAll(db)
        }) ?? []
        return records.map { toChineseWord($0) }
    }

    func getCharactersByDifficulty(_ level: ChineseCharacter.DifficultyLevel) -> [ChineseCharacter] {
        characters.filter { $0.difficulty == level }
    }

    // MARK: - Private fetch methods

    private func fetchCharacters(limit: Int, offset: Int) -> [ChineseCharacter] {
        guard let records = try? db.read({ db in
            try CharacterRecord.limit(limit, offset: offset).fetchAll(db)
        }) else { return [] }

        return records.compactMap { record in
            let strokes = (try? db.read { db in
                try StrokeRecord
                    .filter(Column("character_id") == record.id)
                    .order(Column("stroke_order"))
                    .fetchAll(db)
            }) ?? []
            let examples = (try? db.read { db in
                try ExampleRecord
                    .filter(Column("character_id") == record.id)
                    .order(Column("sort_order"))
                    .fetchAll(db)
            }) ?? []
            return toChineseCharacter(record: record, strokes: strokes, examples: examples)
        }
    }

    private func fetchSingleCharacter(_ char: String) -> ChineseCharacter? {
        guard let record = try? db.read({ db in
            try CharacterRecord.filter(CharacterRecord.Columns.character == char).fetchOne(db)
        }) else { return nil }
        return fetchWithRelations(record)
    }

    private func fetchSearch(query: String) -> [ChineseCharacter] {
        let q = query.lowercased()
        // Strip tone marks from query for accent-insensitive pinyin search
        let qPlain = q.folding(options: .diacriticInsensitive, locale: .current).lowercased()
        let like = "%\(q)%"
        let likePlain = "%\(qPlain)%"
        let records = (try? db.read { db in
            try CharacterRecord
                .filter(
                    CharacterRecord.Columns.character.like(like) ||
                    CharacterRecord.Columns.traditional.like(like) ||
                    CharacterRecord.Columns.pinyin.like(like) ||
                    Column("pinyin_plain").like(likePlain) ||
                    CharacterRecord.Columns.meaning.like(like)
                )
                .fetchAll(db)
        }) ?? []
        return records.compactMap { fetchWithRelations($0) }
    }

    private func fetchWithRelations(_ record: CharacterRecord) -> ChineseCharacter {
        let strokes = (try? db.read { db in
            try StrokeRecord
                .filter(Column("character_id") == record.id)
                .order(Column("stroke_order"))
                .fetchAll(db)
        }) ?? []
        let examples = (try? db.read { db in
            try ExampleRecord
                .filter(Column("character_id") == record.id)
                .order(Column("sort_order"))
                .fetchAll(db)
        }) ?? []
        return toChineseCharacter(record: record, strokes: strokes, examples: examples)
    }

    func fetchSentences(for wordId: String) -> [WordSentence] {
        let records = (try? db.read { db in
            try SentenceRecord
                .filter(Column("word_id") == wordId)
                .order(Column("sort_order"))
                .fetchAll(db)
        }) ?? []
        return records.map { WordSentence(id: UUID(), chinese: $0.chinese, english: $0.english) }
    }

    private func fetchWords() -> [ChineseWord] {
        let records = (try? db.read { db in
            try WordRecord.order(WordRecord.Columns.hskLevel, WordRecord.Columns.word).fetchAll(db)
        }) ?? []
        return records.map { toChineseWord($0) }
    }

    // MARK: - Localized meaning helper

    private func localizedMeaning(en: String, id: String) -> String {
        let appLanguage = UserDefaults.standard.string(forKey: "appLanguage") ?? "en"
        if appLanguage == "id", !id.isEmpty { return id }
        return en
    }

    // MARK: - Model conversion

    private func toChineseWord(_ record: WordRecord) -> ChineseWord {
        ChineseWord(
            id: UUID(uuidString: record.id) ?? UUID(),
            dbId: record.id,
            word: record.word,
            traditional: record.traditional,
            pinyin: record.pinyin,
            meaning: localizedMeaning(en: record.meaning, id: record.meaningId),
            difficulty: ChineseCharacter.DifficultyLevel(rawValue: record.difficulty) ?? .beginner,
            hskLevel: record.hskLevel
        )
    }

    private func toChineseCharacter(record: CharacterRecord, strokes: [StrokeRecord], examples: [ExampleRecord]) -> ChineseCharacter {
        ChineseCharacter(
            id: UUID(uuidString: record.id) ?? UUID.characterID(for: record.character),
            character: record.character,
            traditional: record.traditional,
            pinyin: record.pinyin,
            meaning: localizedMeaning(en: record.meaning, id: record.meaningId),
            strokes: strokes.map {
                StrokeData(order: $0.strokeOrder, path: $0.path, median: $0.median,
                           type: StrokeData.StrokeType(rawValue: $0.strokeType) ?? .horizontal)
            },
            radicals: [],
            examples: examples.map { Example(phrase: $0.phrase, meaning: $0.meaning) },
            difficulty: ChineseCharacter.DifficultyLevel(rawValue: record.difficulty) ?? .beginner,
            hskLevel: record.hskLevel,
            etymologyType: record.etymologyType,
            etymologyHint: record.etymologyHint
        )
    }
}
