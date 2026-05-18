//
//  LearningTopicModels.swift
//  cangjie
//

import Foundation
import SwiftUI

// MARK: - Category

enum TopicCategory: String, CaseIterable, Codable {
    case dailyLife   = "Daily Life"
    case people      = "People & Family"
    case food        = "Food & Drink"
    case travel      = "Travel & Places"
    case commerce    = "Shopping"
    case nature      = "Nature & Time"
    case numbers     = "Numbers"
    case phrases     = "Conversation"
    case tech        = "Tech & Engineering"
    case culture     = "Culture & Names"
    case advanced    = "Advanced (HSK6)"

    var sfSymbol: String {
        switch self {
        case .dailyLife:  return "house.fill"
        case .people:     return "person.2.fill"
        case .food:       return "fork.knife"
        case .travel:     return "airplane"
        case .commerce:   return "cart.fill"
        case .nature:     return "leaf.fill"
        case .numbers:    return "number.circle.fill"
        case .phrases:    return "bubble.left.and.bubble.right.fill"
        case .tech:       return "cpu.fill"
        case .culture:    return "building.columns.fill"
        case .advanced:   return "graduationcap.fill"
        }
    }

    var color: Color {
        switch self {
        case .dailyLife:  return .blue
        case .people:     return .pink
        case .food:       return .orange
        case .travel:     return .indigo
        case .commerce:   return .purple
        case .nature:     return .green
        case .numbers:    return .red
        case .phrases:    return .teal
        case .tech:       return Color(red: 0.2, green: 0.6, blue: 0.5)
        case .culture:    return Color(red: 0.6, green: 0.4, blue: 0.2)
        case .advanced:   return Color(red: 0.4, green: 0.1, blue: 0.6)
        }
    }
}

// MARK: - Topic

struct LearningTopic: Identifiable {
    let id: UUID
    let slug: String
    let title: String
    let subtitle: String
    let category: TopicCategory
    let lessons: [Lesson]
    let estimatedMinutes: Int
    let sfSymbol: String?
    let emoji: String
    let hanzi: String       // representative character shown as seal stamp
    let freeAccess: Bool    // all lessons unlocked regardless of completion order

    var color: Color { category.color }

    init(slug: String, title: String, subtitle: String, category: TopicCategory,
         lessons: [Lesson], estimatedMinutes: Int, sfSymbol: String? = nil, emoji: String,
         hanzi: String = "字", freeAccess: Bool = false) {
        self.id = UUID()
        self.slug = slug
        self.title = title
        self.subtitle = subtitle
        self.category = category
        self.lessons = lessons
        self.estimatedMinutes = estimatedMinutes
        self.sfSymbol = sfSymbol
        self.emoji = emoji
        self.hanzi = hanzi
        self.freeAccess = freeAccess
    }
}

// MARK: - Lesson

struct Lesson: Identifiable {
    let id: UUID
    let order: Int
    let title: String
    let cards: [LearningCard]

    init(order: Int, title: String, cards: [LearningCard]) {
        self.id = UUID()
        self.order = order
        self.title = title
        self.cards = cards
    }
}

// MARK: - Card (enum)

enum LearningCard: Identifiable {
    case vocabulary(VocabCard)
    case phrase(PhraseCard)
    case numberContext(NumberContextCard)

    var id: UUID {
        switch self {
        case .vocabulary(let c):     return c.id
        case .phrase(let c):         return c.id
        case .numberContext(let c):  return c.id
        }
    }
}

// MARK: - VocabCard

struct VocabCard: Identifiable {
    let id: UUID
    let simplified: String
    let traditional: String?
    let pinyin: String
    let meaning: String
    let partOfSpeech: PartOfSpeech
    let sfSymbol: String?
    let emoji: String
    let exampleSentence: String
    let examplePinyin: String
    let exampleMeaning: String
    let tags: [String]

    enum PartOfSpeech: String {
        case noun, verb, adjective, adverb, measure, particle, phrase
    }

    init(simplified: String, traditional: String? = nil, pinyin: String, meaning: String,
         partOfSpeech: PartOfSpeech = .noun, sfSymbol: String? = nil, emoji: String,
         exampleSentence: String, examplePinyin: String, exampleMeaning: String,
         tags: [String] = []) {
        self.id = UUID()
        self.simplified = simplified
        self.traditional = traditional
        self.pinyin = pinyin
        self.meaning = meaning
        self.partOfSpeech = partOfSpeech
        self.sfSymbol = sfSymbol
        self.emoji = emoji
        self.exampleSentence = exampleSentence
        self.examplePinyin = examplePinyin
        self.exampleMeaning = exampleMeaning
        self.tags = tags
    }
}

// MARK: - PhraseCard

struct PhraseCard: Identifiable {
    let id: UUID
    let scenario: ConversationScenario
    let chinese: String
    let pinyin: String
    let english: String
    let formalityLevel: FormalityLevel
    let wordBreakdown: [WordChunk]
    let sfSymbol: String?
    let emoji: String
    let usageNote: String?

    enum FormalityLevel: String {
        case casual = "Casual"
        case polite = "Polite"
        case formal = "Formal"
    }

    init(scenario: ConversationScenario, chinese: String, pinyin: String, english: String,
         formality: FormalityLevel = .polite, breakdown: [WordChunk] = [],
         sfSymbol: String? = nil, emoji: String, usageNote: String? = nil) {
        self.id = UUID()
        self.scenario = scenario
        self.chinese = chinese
        self.pinyin = pinyin
        self.english = english
        self.formalityLevel = formality
        self.wordBreakdown = breakdown
        self.sfSymbol = sfSymbol
        self.emoji = emoji
        self.usageNote = usageNote
    }
}

struct WordChunk: Identifiable {
    let id = UUID()
    let text: String
    let pinyin: String
    let meaning: String
}

enum ConversationScenario: String, CaseIterable {
    case greetings        = "Greetings"
    case shopping         = "Shopping"
    case restaurant       = "Restaurant"
    case transport        = "Transport"
    case directions       = "Directions"
    case hotel            = "Hotel"
    case emergency        = "Emergency"
    case socialCasual     = "Social"
}

// MARK: - NumberContextCard

struct NumberContextCard: Identifiable {
    let id: UUID
    let rule: NumberRule
    let explanation: String
    let contrastPairs: [NumberContrastPair]
    let examples: [NumberExample]

    enum NumberRule: String {
        case erVsLiang      = "二 vs 两"
        case ordinals       = "Ordinals 第..."
        case money          = "Money & Prices"
        case dates          = "Dates & Years"
        case measureWords   = "Measure Words"
        case largeNumbers   = "Large Numbers"
        case phoneNumbers   = "Phone Numbers"
    }

    init(rule: NumberRule, explanation: String,
         contrastPairs: [NumberContrastPair] = [], examples: [NumberExample] = []) {
        self.id = UUID()
        self.rule = rule
        self.explanation = explanation
        self.contrastPairs = contrastPairs
        self.examples = examples
    }
}

struct NumberContrastPair: Identifiable {
    let id = UUID()
    let correctUsage: String
    let correctPinyin: String
    let correctNote: String
    let wrongUsage: String
    let wrongPinyin: String
    let wrongNote: String
}

struct NumberExample: Identifiable {
    let id = UUID()
    let chinese: String
    let pinyin: String
    let english: String
    let context: String
}

// MARK: - Progress

struct TopicProgress: Codable {
    let topicId: UUID
    var completedLessonIds: Set<UUID>
    var cardSeenIds: Set<UUID>
    var cardMasteredIds: Set<UUID>
    var lastStudiedDate: Date?
    var totalQuizzesTaken: Int
    var bestQuizScore: Double

    init(topicId: UUID) {
        self.topicId = topicId
        self.completedLessonIds = []
        self.cardSeenIds = []
        self.cardMasteredIds = []
        self.lastStudiedDate = nil
        self.totalQuizzesTaken = 0
        self.bestQuizScore = 0.0
    }

    func completionRatio(topic: LearningTopic) -> Double {
        guard !topic.lessons.isEmpty else { return 0 }
        return Double(completedLessonIds.count) / Double(topic.lessons.count)
    }

    func isLessonUnlocked(_ lesson: Lesson, in topic: LearningTopic) -> Bool {
        if topic.freeAccess { return true }
        if lesson.order == 1 { return true }
        return completedLessonIds.count >= lesson.order - 1
    }
}
