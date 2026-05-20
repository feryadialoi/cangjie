//
//  SRSStore.swift
//  cangjie
//
//  SM-2 spaced repetition — persisted to UserDefaults.
//

import Foundation
import Combine

// MARK: - Card state

struct SRSCard: Codable, Identifiable {
    let id: String          // character string (e.g. "你")
    var interval: Int       // days until next review (starts at 1)
    var easeFactor: Double  // SM-2 ease factor (starts at 2.5)
    var repetitions: Int    // consecutive correct reviews
    var dueDate: Date       // next review date
    var addedDate: Date

    init(id: String) {
        self.id = id
        self.interval = 1
        self.easeFactor = 2.5
        self.repetitions = 0
        self.dueDate = Date()
        self.addedDate = Date()
    }

    var isDue: Bool {
        dueDate <= Date()
    }
}

// MARK: - Review rating

enum SRSRating: Int {
    case again = 0  // complete blackout
    case hard  = 1  // correct but very difficult
    case good  = 2  // correct with some hesitation
    case easy  = 3  // perfect recall
}

// MARK: - Store

class SRSStore: ObservableObject {
    static let shared = SRSStore()

    @Published private(set) var cards: [String: SRSCard] = [:]

    private let key = "srs_cards_v1"

    private init() {
        load()
    }

    // MARK: - Public API

    var dueCards: [SRSCard] {
        cards.values.filter { $0.isDue }.sorted { $0.dueDate < $1.dueDate }
    }

    var dueCount: Int { dueCards.count }

    func addCard(for characterId: String) {
        guard cards[characterId] == nil else { return }
        cards[characterId] = SRSCard(id: characterId)
        save()
    }

    func removeCard(for characterId: String) {
        cards.removeValue(forKey: characterId)
        save()
    }

    func isAdded(_ characterId: String) -> Bool {
        cards[characterId] != nil
    }

    func review(_ characterId: String, rating: SRSRating) {
        guard var card = cards[characterId] else { return }
        card = applying(rating: rating, to: card)
        cards[characterId] = card
        save()
    }

    // MARK: - SM-2 algorithm

    private func applying(rating: SRSRating, to card: SRSCard) -> SRSCard {
        var c = card
        let q = rating.rawValue  // 0-3, map to SM-2 0-5 scale

        if q < 1 {
            // Again — reset repetitions, short interval
            c.repetitions = 0
            c.interval = 1
        } else {
            switch c.repetitions {
            case 0: c.interval = 1
            case 1: c.interval = 6
            default: c.interval = Int((Double(c.interval) * c.easeFactor).rounded())
            }
            c.repetitions += 1
        }

        // Update ease factor (SM-2 formula, clamped to 1.3 minimum)
        let sm2Q = q == 0 ? 0 : q == 1 ? 3 : q == 2 ? 4 : 5
        c.easeFactor = max(1.3, c.easeFactor + 0.1 - Double(5 - sm2Q) * (0.08 + Double(5 - sm2Q) * 0.02))
        c.dueDate = Calendar.current.date(byAdding: .day, value: c.interval, to: Date()) ?? Date()

        return c
    }

    // MARK: - Persistence

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([String: SRSCard].self, from: data)
        else { return }
        cards = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(cards) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }

    func reset() {
        cards = [:]
        UserDefaults.standard.removeObject(forKey: key)
    }
}
