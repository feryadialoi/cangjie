//
//  CharacterLibraryView.swift
//  cangjie
//

import SwiftUI
import Combine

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
    @State private var debouncedSearch = ""
    @State private var selectedHSK: Int? = nil
    @State private var selectedCharacter: ChineseCharacter?
    @State private var selectedWord: ChineseWord?
    @State private var searchDebounce: AnyCancellable?

    // Cached results — only recomputed when debouncedSearch or selectedHSK changes
    @State private var filteredCharacters: [ChineseCharacter] = []
    @State private var filteredWords: [ChineseWord] = []

    private var availableHSKLevels: [Int] { Array(1...6) + [7] }

    private var entryCount: Int {
        mode == .characters ? filteredCharacters.count : filteredWords.count
    }

    private func applyFilters() {
        DispatchQueue.global(qos: .userInitiated).async {
            let chars: [ChineseCharacter]
            if debouncedSearch.isEmpty {
                chars = selectedHSK == nil ? database.characters
                    : database.characters.filter { $0.hskLevel == selectedHSK }
            } else {
                let results = database.searchCharacters(by: debouncedSearch)
                chars = selectedHSK == nil ? results : results.filter { $0.hskLevel == selectedHSK }
            }

            let words: [ChineseWord]
            if debouncedSearch.isEmpty {
                words = selectedHSK == nil ? database.words
                    : database.words.filter { $0.hskLevel == selectedHSK }
            } else {
                let results = database.searchWords(by: debouncedSearch)
                words = selectedHSK == nil ? results : results.filter { $0.hskLevel == selectedHSK }
            }

            DispatchQueue.main.async {
                filteredCharacters = chars
                filteredWords = words
            }
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            libraryHeader
            modeSegmentedControl
            searchAndFilterBar
            HairlineRule()
            if database.isLoading {
                Spacer()
                ProgressView(L.loading)
                    .foregroundColor(CJColors.inkMidDynamic)
                Spacer()
            } else if mode == .characters {
                characterListView
            } else {
                wordListView
            }
        }
        .background(CJColors.paperDynamic.ignoresSafeArea())
        .onAppear { applyFilters() }
        .onChange(of: database.characters) { _ in applyFilters() }
        .onChange(of: selectedHSK) { _ in applyFilters() }
        .onChange(of: debouncedSearch) { _ in applyFilters() }
        .onChange(of: searchText) { text in
            searchDebounce?.cancel()
            if text.isEmpty {
                debouncedSearch = ""
            } else {
                searchDebounce = Just(text)
                    .delay(for: .milliseconds(300), scheduler: DispatchQueue.main)
                    .sink { debouncedSearch = $0 }
            }
        }
        .sheet(item: $selectedWord) { word in
            NavigationView {
                WordDetailView(word: word, speechSynthesizer: speechSynthesizer)
            }
            .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(item: $selectedCharacter) { character in
            NavigationView {
                CharacterDetailView(character: character, speechSynthesizer: speechSynthesizer)
            }
            .presentationBackground(CJColors.paperDynamic)
        }
    }

    // MARK: - Header

    private var libraryHeader: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(L.libraryTitle)
                .font(Font.custom("Georgia", size: 38))
                .kerning(-0.5)
                .foregroundColor(CJColors.inkDynamic)
            Text("\(entryCount) entries · sorted by level")
                .font(Font.custom("Georgia", size: 13).italic())
                .foregroundColor(CJColors.inkMuteDynamic)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 16)
        .padding(.top, 16)
        .padding(.bottom, 10)
    }

    // MARK: - Mode segmented control

    private var modeSegmentedControl: some View {
        HStack(spacing: 0) {
            ForEach(LibraryMode.allCases, id: \.self) { m in
                Button {
                    withAnimation(.easeInOut(duration: 0.15)) { mode = m }
                } label: {
                    Text(m == .characters ? L.characterTab : L.wordTab)
                        .font(.system(size: 13, weight: mode == m ? .semibold : .regular))
                        .foregroundColor(mode == m ? CJColors.inkDynamic : CJColors.inkMidDynamic)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(
                            mode == m
                                ? CJColors.paperCardDynamic
                                : Color.clear
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
        }
        .padding(3)
        .background(CJColors.paperDeepDynamic)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
        )
        .padding(.horizontal, 16)
        .padding(.bottom, 10)
    }

    // MARK: - Search + HSK filter

    private var searchAndFilterBar: some View {
        VStack(spacing: 8) {
            // Search field
            HStack(spacing: 8) {
                Image(systemName: "magnifyingglass")
                    .font(.system(size: 14))
                    .foregroundColor(CJColors.inkMuteDynamic)
                TextField("", text: $searchText)
                    .font(Font.custom("Georgia", size: 15).italic())
                    .foregroundColor(CJColors.inkDynamic)
                    .placeholder(when: searchText.isEmpty) {
                        Text(L.searchPlaceholder)
                            .font(Font.custom("Georgia", size: 15).italic())
                            .foregroundColor(CJColors.inkFaintDynamic)
                    }
                if !searchText.isEmpty {
                    Button { searchText = ""; debouncedSearch = "" } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(CJColors.paperCardDynamic)
            .clipShape(Capsule())
            .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
            .padding(.horizontal, 16)

            // HSK filter pills
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    HSKFilterPill(title: "ALL", isSelected: selectedHSK == nil) {
                        selectedHSK = nil
                    }
                    ForEach(availableHSKLevels, id: \.self) { level in
                        let label = level == 7 ? "HSK 7-9" : "HSK \(level)"
                        HSKFilterPill(
                            title: label,
                            isSelected: selectedHSK == level,
                            level: level
                        ) {
                            selectedHSK = level
                        }
                    }
                }
                .padding(.horizontal, 16)
            }
        }
        .padding(.vertical, 10)
        .background(CJColors.paperDynamic)
    }

    // MARK: - Character list

    private var characterListView: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(filteredCharacters.enumerated()), id: \.element.id) { index, character in
                    CharacterListRow(
                        index: index + 1,
                        character: character,
                        isMastered: userProgress.masteredCharacters.contains(character.id),
                        onTap: { selectedCharacter = character },
                        onSpeak: { speechSynthesizer.speak(character.character) }
                    )
                    if index < filteredCharacters.count - 1 {
                        HairlineRule()
                            .padding(.leading, 64)
                    }
                }
            }
            .padding(.bottom, 32)
        }
        .background(CJColors.paperDynamic)
    }

    // MARK: - Word list

    private var wordListView: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                ForEach(Array(filteredWords.enumerated()), id: \.element.id) { index, word in
                    WordListRow(
                        index: index + 1,
                        word: word,
                        onTap: { selectedWord = word },
                        onSpeak: { speechSynthesizer.speak(word.word) }
                    )
                    if index < filteredWords.count - 1 {
                        HairlineRule()
                            .padding(.leading, 64)
                    }
                }
            }
            .padding(.bottom, 32)
        }
        .background(CJColors.paperDynamic)
    }
}

// MARK: - Placeholder helper

extension View {
    func placeholder<Content: View>(
        when shouldShow: Bool,
        alignment: Alignment = .leading,
        @ViewBuilder placeholder: () -> Content
    ) -> some View {
        ZStack(alignment: alignment) {
            placeholder().opacity(shouldShow ? 1 : 0)
            self
        }
    }
}

// MARK: - HSK filter pill

struct HSKFilterPill: View {
    let title: String
    let isSelected: Bool
    var level: Int? = nil
    let action: () -> Void

    private var accentColor: Color {
        if let level = level {
            return HSKColors.foreground(for: level)
        }
        return CJColors.inkSoftDynamic
    }

    var body: some View {
        Button(action: action) {
            Text(title.uppercased())
                .font(.system(size: 10, weight: .semibold))
                .kerning(0.8)
                .foregroundColor(isSelected ? CJColors.paperDynamic : accentColor)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(isSelected ? accentColor : Color.clear)
                .clipShape(Capsule())
                .overlay(
                    Capsule().strokeBorder(
                        isSelected ? accentColor : CJColors.ruleDynamic,
                        lineWidth: 0.5
                    )
                )
        }
    }
}

// MARK: - Character list row (dictionary style)

struct CharacterListRow: View {
    let index: Int
    let character: ChineseCharacter
    let isMastered: Bool
    let onTap: () -> Void
    let onSpeak: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Row number
                Text("\(index)")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(CJColors.inkFaintDynamic)
                    .frame(width: 32, alignment: .trailing)

                // Large hanzi
                Text(character.character)
                    .font(CJFont.hanLarge(32))
                    .foregroundColor(CJColors.inkDynamic)
                    .frame(width: 40, alignment: .center)

                // Pinyin + gloss
                VStack(alignment: .leading, spacing: 2) {
                    PinyinText(text: character.pinyin, size: 14)
                    Text(character.meaning)
                        .font(Font.custom("Georgia", size: 13).italic())
                        .foregroundColor(CJColors.inkMidDynamic)
                        .lineLimit(1)
                }

                Spacer()

                // HSK badge
                HSKBadge(level: character.hskLevel)

                // Mastered indicator
                if isMastered {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 13))
                        .foregroundColor(CJColors.mossDynamic)
                }

                SpeakerButton(action: onSpeak, size: 30)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .background(CJColors.paperDynamic)
    }
}

// MARK: - Word list row (dictionary style)

struct WordListRow: View {
    let index: Int
    let word: ChineseWord
    let onTap: () -> Void
    let onSpeak: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Row number
                Text("\(index)")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(CJColors.inkFaintDynamic)
                    .frame(width: 32, alignment: .trailing)

                // Word
                Text(word.word)
                    .font(CJFont.hanLarge(26))
                    .foregroundColor(CJColors.inkDynamic)
                    .frame(minWidth: 40, alignment: .leading)

                // Pinyin + gloss
                VStack(alignment: .leading, spacing: 2) {
                    PinyinText(text: word.pinyin, size: 13)
                    Text(word.meaning)
                        .font(Font.custom("Georgia", size: 12).italic())
                        .foregroundColor(CJColors.inkMidDynamic)
                        .lineLimit(1)
                }

                Spacer()

                // HSK badge
                HSKBadge(level: word.hskLevel)

                SpeakerButton(action: onSpeak, size: 30)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
        .background(CJColors.paperDynamic)
    }
}

#Preview {
    CharacterLibraryView()
}
