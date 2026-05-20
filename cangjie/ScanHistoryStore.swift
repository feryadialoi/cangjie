//
//  ScanHistoryStore.swift
//  cangjie
//

import Foundation
import Combine

struct ScanHistoryEntry: Codable, Identifiable {
    let id: UUID
    let character: String
    let pinyin: String
    let meaning: String
    let hskLevel: Int
    let scannedAt: Date

    init(character: String, pinyin: String, meaning: String, hskLevel: Int) {
        self.id = UUID()
        self.character = character
        self.pinyin = pinyin
        self.meaning = meaning
        self.hskLevel = hskLevel
        self.scannedAt = Date()
    }
}

class ScanHistoryStore: ObservableObject {
    static let shared = ScanHistoryStore()

    @Published private(set) var entries: [ScanHistoryEntry] = []

    private let key = "scan_history_v1"
    private let maxEntries = 200

    private init() { load() }

    func record(_ char: ChineseCharacter) {
        // Don't duplicate if same character scanned recently (within 10s)
        if let last = entries.first, last.character == char.character,
           Date().timeIntervalSince(last.scannedAt) < 10 { return }

        let entry = ScanHistoryEntry(
            character: char.character,
            pinyin: char.pinyin,
            meaning: char.meaning,
            hskLevel: char.hskLevel
        )
        entries.insert(entry, at: 0)
        if entries.count > maxEntries { entries = Array(entries.prefix(maxEntries)) }
        save()
    }

    func clear() {
        entries = []
        UserDefaults.standard.removeObject(forKey: key)
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: key),
              let decoded = try? JSONDecoder().decode([ScanHistoryEntry].self, from: data)
        else { return }
        entries = decoded
    }

    private func save() {
        guard let data = try? JSONEncoder().encode(entries) else { return }
        UserDefaults.standard.set(data, forKey: key)
    }
}
