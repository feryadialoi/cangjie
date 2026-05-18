//
//  CharacterLibraryView.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import SwiftUI

enum LibraryMode: String, CaseIterable {
    case characters = "Characters"
    case words      = "Words"
}

struct CharacterLibraryView: View {
    @ObservedObject private var database = ChineseCharacterDatabase.shared
    @StateObject private var speechSynthesizer = ChineseSpeechSynthesizer()
    @StateObject private var userProgress = UserProgress()

    @State private var mode: LibraryMode = .characters
    @State private var searchText = ""
    @State private var selectedHSK: Int? = nil
    @State private var selectedCharacter: ChineseCharacter?
    @State private var selectedWord: ChineseWord?
    @State private var showingWiki = false
    @State private var showingSettings = false

    private var availableHSKLevels: [Int] { Array(1...6) + [7] }

    private var filteredCharacters: [ChineseCharacter] {
        var list = searchText.isEmpty ? database.characters : database.searchCharacters(by: searchText)
        if let hsk = selectedHSK { list = list.filter { $0.hskLevel == hsk } }
        return list
    }

    private var filteredWords: [ChineseWord] {
        var list = searchText.isEmpty ? database.words : database.searchWords(by: searchText)
        if let hsk = selectedHSK { list = list.filter { $0.hskLevel == hsk } }
        return list
    }

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack {
                Text("Library")
                    .font(.largeTitle).bold()
                Spacer()
                Menu {
                    Button { showingWiki = true } label: {
                        Label("Wiki", systemImage: "book.pages")
                    }
                    Button { showingSettings = true } label: {
                        Label("Settings", systemImage: "gearshape")
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .font(.title3)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
            .padding(.bottom, 4)

            // Segmented control
            Picker("Mode", selection: $mode) {
                ForEach(LibraryMode.allCases, id: \.self) { m in
                    Text(m.rawValue).tag(m)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal, 16)
            .padding(.bottom, 8)

            // Search + HSK filter
            SearchAndFilterSection(
                searchText: $searchText,
                selectedHSK: $selectedHSK,
                availableHSKLevels: availableHSKLevels
            )

            // Stats
            StatsSection(
                userProgress: userProgress,
                database: database,
                filteredCount: mode == .characters ? filteredCharacters.count : filteredWords.count,
                mode: mode
            )

            // Content
            if database.isLoading {
                Spacer()
                ProgressView("Loading...")
                Spacer()
            } else if mode == .characters {
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ForEach(filteredCharacters) { character in
                            CharacterCard(
                                character: character,
                                userProgress: userProgress,
                                onTap: { selectedCharacter = character },
                                onSpeak: { speechSynthesizer.speak(character.character) }
                            )
                        }
                    }
                    .padding()
                }
            } else {
                ScrollView {
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        ForEach(filteredWords) { word in
                            WordCard(
                                word: word,
                                onTap: { selectedWord = word },
                                onSpeak: { speechSynthesizer.speak(word.word) }
                            )
                        }
                    }
                    .padding()
                }
            }
        }
        .sheet(isPresented: $showingWiki) { WikiView() }
        .sheet(isPresented: $showingSettings) { SettingsView() }
        .sheet(item: $selectedWord) { word in
            NavigationView {
                WordDetailView(word: word, speechSynthesizer: speechSynthesizer)
            }
            .presentationBackground(Color(UIColor.systemGroupedBackground))
        }
        .sheet(item: $selectedCharacter) { character in
            NavigationView {
                CharacterDetailView(character: character, speechSynthesizer: speechSynthesizer)
            }
            .presentationBackground(Color(UIColor.systemGroupedBackground))
        }
    }
}

struct SearchAndFilterSection: View {
    @Binding var searchText: String
    @Binding var selectedHSK: Int?
    let availableHSKLevels: [Int]

    private let hskColors: [Int: Color] = [
        1: .green, 2: .blue, 3: .orange, 4: .red, 5: .purple, 6: .pink, 7: .brown
    ]

    var body: some View {
        VStack(spacing: 10) {
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                TextField("Search hanzi, pinyin, or meaning", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    DifficultyFilterChip(title: "All", isSelected: selectedHSK == nil, color: .gray) {
                        selectedHSK = nil
                    }
                    ForEach(availableHSKLevels, id: \.self) { level in
                        DifficultyFilterChip(
                            title: level == 7 ? "HSK 7-9" : "HSK \(level)",
                            isSelected: selectedHSK == level,
                            color: hskColors[level] ?? .gray
                        ) {
                            selectedHSK = level
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 8)
        .background(Color(UIColor.systemGray6))
    }
}

struct DifficultyFilterChip: View {
    let title: String
    let isSelected: Bool
    let color: Color
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(isSelected ? .white : color)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? color : Color.clear)
                .clipShape(Capsule())
                .overlay(Capsule().strokeBorder(color, lineWidth: 1.5))
        }
    }
}

struct StatsSection: View {
    let userProgress: UserProgress
    let database: ChineseCharacterDatabase
    let filteredCount: Int
    let mode: LibraryMode

    private var total: Int {
        mode == .characters ? database.characters.count : database.words.count
    }

    var body: some View {
        HStack(spacing: 0) {
            StatItem(
                title: "Learned",
                value: "\(userProgress.masteredCharacters.count)",
                icon: "checkmark.circle.fill",
                color: .green
            )

            Divider().frame(height: 40)

            StatItem(
                title: filteredCount == total ? "Total" : "Showing",
                value: filteredCount == total
                    ? "\(total)"
                    : "\(filteredCount)/\(total)",
                icon: "books.vertical.fill",
                color: .blue
            )

            Divider().frame(height: 40)

            StatItem(
                title: "Streak",
                value: "\(userProgress.currentStreak)",
                icon: "flame.fill",
                color: .orange
            )
        }
        .padding(.vertical, 12)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.08), radius: 6, x: 0, y: 2)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
    }
}

struct StatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }
}

struct CharacterCard: View {
    let character: ChineseCharacter
    let userProgress: UserProgress
    let onTap: () -> Void
    let onSpeak: () -> Void
    
    private var isMastered: Bool {
        userProgress.masteredCharacters.contains(character.id)
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // Character display
            Group {
                if let trad = character.traditional {
                    Text("\(character.character) (\(trad))")
                        .minimumScaleFactor(0.6)
                        .lineLimit(1)
                } else {
                    Text(character.character)
                }
            }
            .font(.system(size: 36, weight: .light, design: .serif))
            .foregroundColor(.primary)

            // Pinyin
            Text(character.pinyin)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
            
            // Meaning
            Text(character.meaning)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(2)
                .multilineTextAlignment(.center)
            
            // Status indicators
            HStack(spacing: 6) {
                // HSK level badge
                Text("HSK\(character.hskLevel)")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(character.difficulty.color)
                    .padding(.horizontal, 5)
                    .padding(.vertical, 2)
                    .background(character.difficulty.color.opacity(0.12))
                    .clipShape(Capsule())

                // Mastery status
                if isMastered {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.caption)
                        .foregroundColor(.green)
                }
                
                Spacer()
                
                // Speak button
                Button(action: onSpeak) {
                    Image(systemName: "speaker.wave.1.fill")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
        }
        .padding(12)
        .frame(height: 140)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(isMastered ? Color.green : Color.clear, lineWidth: 2)
                )
                .shadow(radius: 2)
        )
        .onTapGesture {
            onTap()
        }
    }
}

struct WordCard: View {
    let word: ChineseWord
    let onTap: () -> Void
    let onSpeak: () -> Void

    private let hskColors: [Int: Color] = [
        1: .green, 2: .blue, 3: .orange, 4: .red, 5: .purple, 6: .pink, 7: .brown
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text(word.word)
                    .font(.system(size: 28, weight: .light, design: .serif))
                    .foregroundColor(.primary)
                Spacer()
                Button(action: onSpeak) {
                    Image(systemName: "speaker.wave.1.fill")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }

            Text(word.pinyin)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.blue)

            Text(word.meaning)
                .font(.caption2)
                .foregroundColor(.secondary)
                .lineLimit(2)

            Text("HSK\(word.hskLevel)")
                .font(.system(size: 9, weight: .bold))
                .foregroundColor(hskColors[word.hskLevel] ?? .gray)
                .padding(.horizontal, 5)
                .padding(.vertical, 2)
                .background((hskColors[word.hskLevel] ?? .gray).opacity(0.12))
                .clipShape(Capsule())
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(color: .black.opacity(0.05), radius: 4, x: 0, y: 2)
        )
        .onTapGesture { onTap() }
    }
}

#Preview {
    CharacterLibraryView()
}