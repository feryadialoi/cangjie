//
//  Models.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import Foundation
import SwiftUI
import Combine

// MARK: - Character Model
struct ChineseCharacter: Identifiable, Codable, Hashable {
    let id = UUID()
    let character: String
    let traditional: String?   // nil if same as simplified
    let pinyin: String
    let meaning: String
    let strokes: [StrokeData]
    let radicals: [String]
    let examples: [Example]
    let difficulty: DifficultyLevel

    var displayCharacter: String {
        if let trad = traditional {
            return "\(character) (\(trad))"
        }
        return character
    }
    
    enum DifficultyLevel: String, CaseIterable, Codable {
        case beginner = "Beginner"
        case intermediate = "Intermediate"
        case advanced = "Advanced"
        
        var color: Color {
            switch self {
            case .beginner: return .green
            case .intermediate: return .orange
            case .advanced: return .red
            }
        }
    }
}

// MARK: - Example phrase
struct Example: Identifiable, Codable, Hashable {
    let id = UUID()
    let phrase: String
    let meaning: String
}

// MARK: - Stroke Data
struct StrokeData: Identifiable, Codable, Hashable {
    let id = UUID()
    let order: Int
    let path: String // SVG path data
    let type: StrokeType
    
    enum StrokeType: String, CaseIterable, Codable {
        case horizontal = "一"
        case vertical = "丨"
        case leftFalling = "丿"
        case rightFalling = "丶"
        case turning = "乛"
        
        var description: String {
            switch self {
            case .horizontal: return "Horizontal"
            case .vertical: return "Vertical"
            case .leftFalling: return "Left-falling"
            case .rightFalling: return "Right-falling"
            case .turning: return "Turning"
            }
        }
    }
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
    
    func markCharacterMastered(_ characterId: UUID) {
        masteredCharacters.insert(characterId)
        totalCharactersLearned = masteredCharacters.count
        currentStreak += 1
    }
    
    func addPracticeSession(_ session: PracticeSession) {
        practiceSessions.append(session)
    }
    
    func getAccuracyForCharacter(_ characterId: UUID) -> Double {
        let sessions = practiceSessions.filter { $0.characterId == characterId }
        guard !sessions.isEmpty else { return 0.0 }
        
        let totalAccuracy = sessions.reduce(0.0) { $0 + $1.strokeAccuracy }
        return totalAccuracy / Double(sessions.count)
    }
}