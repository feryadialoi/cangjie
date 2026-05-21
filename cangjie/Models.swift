//
//  Models.swift
//  cangjie
//

import Foundation
import SwiftUI
import Combine
import CryptoKit

// MARK: - Deterministic UUID helper (UUID v5 style via SHA-256)
extension UUID {
    /// Produces a stable, deterministic UUID from a Chinese character string.
    /// Same input always yields the same UUID — preserves UserProgress across app updates.
    static func characterID(for hanzi: String) -> UUID {
        let input = "cangjie.character." + hanzi
        let digest = SHA256.hash(data: Data(input.utf8))
        var bytes = Array(digest.prefix(16))
        bytes[6] = (bytes[6] & 0x0F) | 0x50  // version 5
        bytes[8] = (bytes[8] & 0x3F) | 0x80  // RFC 4122 variant
        return UUID(uuid: (
            bytes[0],  bytes[1],  bytes[2],  bytes[3],
            bytes[4],  bytes[5],  bytes[6],  bytes[7],
            bytes[8],  bytes[9],  bytes[10], bytes[11],
            bytes[12], bytes[13], bytes[14], bytes[15]
        ))
    }
}

// MARK: - Character Model
struct ChineseCharacter: Identifiable, Codable, Hashable {
    let id: UUID                 // explicit — use UUID.characterID(for: character)
    let character: String
    let traditional: String?     // nil if same as simplified
    let pinyin: String
    let meaning: String
    let strokes: [StrokeData]
    let radicals: [String]
    let examples: [Example]
    let difficulty: DifficultyLevel
    let hskLevel: Int            // 1-6, official HSK standard level
    let etymologyType: String    // pictographic / ideographic / pictophonetic
    let etymologyHint: String    // short origin description

    var displayCharacter: String {
        if let trad = traditional {
            return "\(character) (\(trad))"
        }
        return character
    }

    enum DifficultyLevel: String, CaseIterable, Codable {
        case beginner     = "Beginner"
        case intermediate = "Intermediate"
        case advanced     = "Advanced"
        case master       = "Master"

        var color: Color {
            switch self {
            case .beginner:     return .green
            case .intermediate: return .orange
            case .advanced:     return .red
            case .master:       return .purple
            }
        }
    }
}

// MARK: - Example phrase
struct Example: Identifiable, Codable, Hashable {
    let id: UUID
    let phrase: String
    let meaning: String

    init(phrase: String, meaning: String) {
        self.id = UUID()
        self.phrase = phrase
        self.meaning = meaning
    }
}

// MARK: - Stroke Data
struct StrokeData: Identifiable, Codable, Hashable {
    let id: UUID
    let order: Int
    let path: String      // SVG path string from makemeahanzi
    let median: String    // JSON array of [x,y] points — center line for direction arrow
    let type: StrokeType

    init(order: Int, path: String, median: String = "[]", type: StrokeType) {
        self.id = UUID()
        self.order = order
        self.path = path
        self.median = median
        self.type = type
    }

    enum StrokeType: String, CaseIterable, Codable {
        case horizontal  = "一"
        case vertical    = "丨"
        case leftFalling = "丿"
        case rightFalling = "丶"
        case turning     = "乛"

        var description: String {
            switch self {
            case .horizontal:   return "Horizontal"
            case .vertical:     return "Vertical"
            case .leftFalling:  return "Left-falling"
            case .rightFalling: return "Right-falling"
            case .turning:      return "Turning"
            }
        }
    }
}

// MARK: - Word Sentence
struct WordSentence: Identifiable, Codable, Hashable {
    let id: UUID
    let chinese: String
    let english: String
}

// MARK: - Word Model
struct ChineseWord: Identifiable, Codable, Hashable {
    let id: UUID
    let dbId: String
    let word: String
    let traditional: String?
    let pinyin: String
    let meaning: String
    let difficulty: ChineseCharacter.DifficultyLevel
    let hskLevel: Int
}

// MARK: - Recognition Result
struct RecognitionResult: Identifiable {
    let id = UUID()
    let character: ChineseCharacter
    let confidence: Double
    let boundingBox: CGRect
}

// MARK: - Practice Session
struct PracticeSession: Identifiable, Codable {
    let id = UUID()
    let characterId: UUID
    let date: Date
    let strokeAccuracy: Double
    let completionTime: TimeInterval
    let attempts: Int
}

// MARK: - User Progress
class UserProgress: ObservableObject {
    @Published var masteredCharacters: Set<UUID> = []
    @Published var practiceSessions: [PracticeSession] = []
    @Published var currentStreak: Int = 0
    @Published var totalCharactersLearned: Int = 0
    @Published var topicProgresses: [String: TopicProgress] = [:]

    func markCharacterMastered(_ characterId: UUID) {
        masteredCharacters.insert(characterId)
        totalCharactersLearned = masteredCharacters.count
        currentStreak += 1
    }

    func addPracticeSession(_ session: PracticeSession) {
        practiceSessions.append(session)
    }

    func topicProgress(for slug: String, topicId: UUID) -> TopicProgress {
        topicProgresses[slug] ?? TopicProgress(topicId: topicId)
    }

    func markLessonComplete(_ lessonId: UUID, slug: String, topicId: UUID) {
        var p = topicProgress(for: slug, topicId: topicId)
        p.completedLessonIds.insert(lessonId)
        p.lastStudiedDate = Date()
        topicProgresses[slug] = p
        currentStreak = max(currentStreak, 1)
    }

    func markCardSeen(_ cardId: UUID, slug: String, topicId: UUID) {
        var p = topicProgress(for: slug, topicId: topicId)
        p.cardSeenIds.insert(cardId)
        p.lastStudiedDate = Date()
        topicProgresses[slug] = p
    }

    func markCardMastered(_ cardId: UUID, slug: String, topicId: UUID) {
        var p = topicProgress(for: slug, topicId: topicId)
        p.cardMasteredIds.insert(cardId)
        topicProgresses[slug] = p
    }

    func recordQuizScore(_ score: Double, slug: String, topicId: UUID) {
        var p = topicProgress(for: slug, topicId: topicId)
        p.totalQuizzesTaken += 1
        p.bestQuizScore = max(p.bestQuizScore, score)
        topicProgresses[slug] = p
    }

    func getAccuracyForCharacter(_ characterId: UUID) -> Double {
        let sessions = practiceSessions.filter { $0.characterId == characterId }
        guard !sessions.isEmpty else { return 0.0 }
        return sessions.reduce(0.0) { $0 + $1.strokeAccuracy } / Double(sessions.count)
    }
}
