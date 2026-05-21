//
//  CharacterRecord.swift
//  cangjie
//

import Foundation
import GRDB

// MARK: - characters table

struct CharacterRecord: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "characters"

    var id: String
    var character: String
    var traditional: String?
    var pinyin: String
    var pinyinPlain: String
    var meaning: String
    var meaningId: String
    var etymologyType: String
    var etymologyHint: String
    var difficulty: String
    var hskLevel: Int
    var strokeCount: Int

    enum CodingKeys: String, CodingKey {
        case id, character, traditional, pinyin, meaning, difficulty
        case pinyinPlain   = "pinyin_plain"
        case meaningId     = "meaning_id"
        case etymologyType = "etymology_type"
        case etymologyHint = "etymology_hint"
        case hskLevel      = "hsk_level"
        case strokeCount   = "stroke_count"
    }

    static let strokes  = hasMany(StrokeRecord.self,  using: ForeignKey(["character_id"]))
    static let examples = hasMany(ExampleRecord.self, using: ForeignKey(["character_id"]))

    enum Columns {
        static let id         = Column("id")
        static let character  = Column("character")
        static let traditional = Column("traditional")
        static let pinyin     = Column("pinyin")
        static let meaning    = Column("meaning")
        static let difficulty = Column("difficulty")
    }
}

// MARK: - strokes table

struct StrokeRecord: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "strokes"

    var id: String
    var characterId: String
    var strokeOrder: Int
    var path: String
    var strokeType: String
    var median: String

    enum CodingKeys: String, CodingKey {
        case id, path, median
        case characterId = "character_id"
        case strokeOrder = "stroke_order"
        case strokeType  = "stroke_type"
    }
}

// MARK: - examples table

struct ExampleRecord: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "examples"

    var id: String
    var characterId: String
    var sortOrder: Int
    var phrase: String
    var meaning: String

    enum CodingKeys: String, CodingKey {
        case id, phrase, meaning
        case characterId = "character_id"
        case sortOrder   = "sort_order"
    }
}

// MARK: - JOIN result (character + strokes + examples)

struct CharacterWithRelations: Decodable, FetchableRecord {
    var character: CharacterRecord
    var strokes: [StrokeRecord]
    var examples: [ExampleRecord]
}

// MARK: - words table

struct WordRecord: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "words"

    var id: String
    var word: String
    var traditional: String?
    var pinyin: String
    var pinyinPlain: String
    var meaning: String
    var meaningId: String
    var difficulty: String
    var hskLevel: Int

    enum CodingKeys: String, CodingKey {
        case id, word, traditional, pinyin, meaning, difficulty
        case pinyinPlain = "pinyin_plain"
        case meaningId   = "meaning_id"
        case hskLevel    = "hsk_level"
    }

    enum Columns {
        static let word       = Column("word")
        static let pinyin     = Column("pinyin")
        static let meaning    = Column("meaning")
        static let difficulty = Column("difficulty")
        static let hskLevel   = Column("hsk_level")
    }
}

// MARK: - sentences table

struct SentenceRecord: Codable, FetchableRecord, PersistableRecord {
    static let databaseTableName = "sentences"

    var id: String
    var wordId: String
    var sortOrder: Int
    var chinese: String
    var english: String

    enum CodingKeys: String, CodingKey {
        case id, chinese, english
        case wordId    = "word_id"
        case sortOrder = "sort_order"
    }
}
