//
//  ScanHistoryView.swift
//  cangjie
//

import SwiftUI

struct ScanHistoryView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var store = ScanHistoryStore.shared
    @StateObject private var speech = ChineseSpeechSynthesizer()
    @State private var selectedCharacter: ChineseCharacter?
    @State private var showingClearAlert = false
    private let db = ChineseCharacterDatabase.shared

    private var dateFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateStyle = .none
        f.timeStyle = .short
        return f
    }()

    private var grouped: [(String, [ScanHistoryEntry])] {
        let cal = Calendar.current
        let grouped = Dictionary(grouping: store.entries) { entry -> String in
            if cal.isDateInToday(entry.scannedAt) { return L.today }
            if cal.isDateInYesterday(entry.scannedAt) { return L.yesterday }
            let f = DateFormatter()
            f.dateStyle = .medium
            f.timeStyle = .none
            return f.string(from: entry.scannedAt)
        }
        let order = [L.today, L.yesterday]
        let keys = grouped.keys.sorted { a, b in
            let ai = order.firstIndex(of: a) ?? 99
            let bi = order.firstIndex(of: b) ?? 99
            return ai < bi
        }
        return keys.compactMap { key in
            guard let entries = grouped[key] else { return nil }
            return (key, entries)
        }
    }

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()

                if store.entries.isEmpty {
                    VStack(spacing: 12) {
                        Text("扫")
                            .font(CJFont.hanLarge(64))
                            .foregroundColor(CJColors.inkFaintDynamic)
                        Text(L.noScanHistory)
                            .font(Font.custom("Georgia", size: 16).italic())
                            .foregroundColor(CJColors.inkMuteDynamic)
                        Text(L.scanHistoryHint)
                            .font(.system(size: 13))
                            .foregroundColor(CJColors.inkFaintDynamic)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 40)
                    }
                } else {
                    List {
                        ForEach(grouped, id: \.0) { day, entries in
                            Section {
                                ForEach(entries) { entry in
                                    Button {
                                        if let char = db.findCharacter(entry.character) {
                                            selectedCharacter = char
                                        }
                                    } label: {
                                        ScanHistoryRow(entry: entry, timeFormatter: dateFormatter)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .listRowBackground(CJColors.paperDynamic)
                                    .listRowSeparatorTint(CJColors.ruleDynamic)
                                }
                            } header: {
                                Text(day.uppercased())
                                    .font(.system(size: 9, weight: .semibold))
                                    .kerning(1.5)
                                    .foregroundColor(CJColors.inkMuteDynamic)
                            }
                        }
                    }
                    .listStyle(.plain)
                    .background(CJColors.paperDynamic)
                    .scrollContentBackground(.hidden)
                }
            }
            .navigationTitle(L.scanHistory)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !store.entries.isEmpty {
                        Button(L.clear) { showingClearAlert = true }
                            .font(.system(size: 13))
                            .foregroundColor(CJColors.vermillionDynamic)
                    }
                }
            }
            .alert(L.clearHistory, isPresented: $showingClearAlert) {
                Button(L.cancel, role: .cancel) { }
                Button(L.clear, role: .destructive) { store.clear() }
            } message: {
                Text(L.clearHistoryMsg)
            }
            .sheet(item: $selectedCharacter) { char in
                NavigationView {
                    CharacterDetailView(character: char, speechSynthesizer: speech)
                }
                .presentationBackground(CJColors.paperDynamic)
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Row

private struct ScanHistoryRow: View {
    let entry: ScanHistoryEntry
    let timeFormatter: DateFormatter

    var body: some View {
        HStack(spacing: 14) {
            Text(entry.character)
                .font(CJFont.hanLarge(36))
                .foregroundColor(CJColors.inkDynamic)
                .frame(width: 44)

            VStack(alignment: .leading, spacing: 3) {
                HStack(spacing: 8) {
                    Text(entry.pinyin)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(CJColors.vermillionDynamic)
                    HSKBadge(level: entry.hskLevel)
                }
                Text(entry.meaning)
                    .font(Font.custom("Georgia", size: 13).italic())
                    .foregroundColor(CJColors.inkMidDynamic)
                    .lineLimit(1)
            }

            Spacer()

            Text(timeFormatter.string(from: entry.scannedAt))
                .font(.system(size: 11))
                .foregroundColor(CJColors.inkFaintDynamic)
        }
        .padding(.vertical, 6)
    }
}
