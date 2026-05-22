//
//  AchievementStore.swift
//  cangjie
//

import Foundation
import Combine

// MARK: - Achievement definition

struct Achievement: Identifiable, Codable {
    let id: String
    let title: String
    let description: String
    let icon: String          // SF Symbol name
    let category: Category
    let threshold: Int        // target value to unlock
    var unlockedAt: Date?

    var isUnlocked: Bool { unlockedAt != nil }

    enum Category: String, Codable {
        case streak, characters, writing, cards
    }
}

// MARK: - Store

class AchievementStore: ObservableObject {
    static let shared = AchievementStore()

    @Published private(set) var achievements: [Achievement]
    @Published private(set) var recentlyUnlocked: Achievement? = nil

    private let key = "achievements_v1"

    // MARK: - All defined achievements

    static let all: [Achievement] = [
        // Streak
        Achievement(id: "streak_1",   title: "First Step",       description: "Study for 1 day",           icon: "flame",          category: .streak,     threshold: 1),
        Achievement(id: "streak_7",   title: "One Week",         description: "7-day study streak",         icon: "flame.fill",     category: .streak,     threshold: 7),
        Achievement(id: "streak_30",  title: "Iron Will",        description: "30-day study streak",        icon: "bolt.fill",      category: .streak,     threshold: 30),
        Achievement(id: "streak_100", title: "Century Scholar",  description: "100-day study streak",       icon: "crown.fill",     category: .streak,     threshold: 100),

        // Characters learned
        Achievement(id: "chars_10",   title: "First Characters", description: "Master 10 characters",       icon: "character",      category: .characters, threshold: 10),
        Achievement(id: "chars_50",   title: "Growing Lexicon",  description: "Master 50 characters",       icon: "text.book.closed", category: .characters, threshold: 50),
        Achievement(id: "chars_100",  title: "Hundred Club",     description: "Master 100 characters",      icon: "100.circle",     category: .characters, threshold: 100),
        Achievement(id: "chars_500",  title: "Half Thousand",    description: "Master 500 characters",      icon: "star.fill",      category: .characters, threshold: 500),
        Achievement(id: "chars_1000", title: "Thousand Master",  description: "Master 1,000 characters",    icon: "seal.fill",      category: .characters, threshold: 1000),

        // Practice writing
        Achievement(id: "write_10",   title: "First Strokes",    description: "Complete 10 writing sessions",  icon: "pencil",         category: .writing,    threshold: 10),
        Achievement(id: "write_50",   title: "Brush Apprentice", description: "Complete 50 writing sessions",  icon: "pencil.and.outline", category: .writing, threshold: 50),
        Achievement(id: "write_100",  title: "Calligrapher",     description: "Complete 100 writing sessions", icon: "paintbrush.fill", category: .writing,   threshold: 100),

        // Cards reviewed
        Achievement(id: "cards_100",  title: "Card Starter",     description: "Review 100 cards",           icon: "rectangle.stack",       category: .cards, threshold: 100),
        Achievement(id: "cards_500",  title: "Card Collector",   description: "Review 500 cards",           icon: "rectangle.stack.fill",  category: .cards, threshold: 500),
        Achievement(id: "cards_1000", title: "Card Master",      description: "Review 1,000 cards",         icon: "crown",                 category: .cards, threshold: 1000),
    ]

    private init() {
        // Load saved unlock dates, merge with static definitions
        if let data = UserDefaults.standard.data(forKey: key),
           let saved = try? JSONDecoder().decode([String: Date].self, from: data) {
            achievements = AchievementStore.all.map { a in
                var copy = a
                copy.unlockedAt = saved[a.id]
                return copy
            }
        } else {
            achievements = AchievementStore.all
        }
    }

    // MARK: - Check & unlock

    func check(streak: Int, charactersMastered: Int, writingSessions: Int, cardsReviewed: Int) {
        var unlockDates = loadUnlockDates()
        var newUnlock: Achievement? = nil

        for i in achievements.indices {
            guard !achievements[i].isUnlocked else { continue }
            let value: Int
            switch achievements[i].category {
            case .streak:     value = streak
            case .characters: value = charactersMastered
            case .writing:    value = writingSessions
            case .cards:      value = cardsReviewed
            }
            if value >= achievements[i].threshold {
                let now = Date()
                achievements[i].unlockedAt = now
                unlockDates[achievements[i].id] = now
                newUnlock = achievements[i]
            }
        }

        if !unlockDates.isEmpty {
            save(unlockDates)
        }

        if let unlock = newUnlock {
            DispatchQueue.main.async {
                self.recentlyUnlocked = unlock
                // Auto-clear after 4 seconds
                DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
                    if self.recentlyUnlocked?.id == unlock.id {
                        self.recentlyUnlocked = nil
                    }
                }
            }
        }
    }

    var unlockedCount: Int { achievements.filter(\.isUnlocked).count }
    var totalCount: Int { achievements.count }

    // MARK: - Persistence

    private func loadUnlockDates() -> [String: Date] {
        guard let data = UserDefaults.standard.data(forKey: key),
              let saved = try? JSONDecoder().decode([String: Date].self, from: data)
        else { return [:] }
        return saved
    }

    private func save(_ dates: [String: Date]) {
        guard let data = try? JSONEncoder().encode(dates) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
