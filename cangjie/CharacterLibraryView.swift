//
//  CharacterLibraryView.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import SwiftUI

struct CharacterLibraryView: View {
    @ObservedObject private var database = ChineseCharacterDatabase.shared
    @StateObject private var speechSynthesizer = ChineseSpeechSynthesizer()
    @StateObject private var userProgress = UserProgress()

    @State private var searchText = ""
    @State private var selectedDifficulty: ChineseCharacter.DifficultyLevel? = nil
    @State private var selectedCharacter: ChineseCharacter?
    @State private var showingWiki = false
    
    private var filteredCharacters: [ChineseCharacter] {
        var characters = database.characters
        
        // Filter by difficulty if selected
        if let difficulty = selectedDifficulty {
            characters = characters.filter { $0.difficulty == difficulty }
        }
        
        // Filter by search text
        if !searchText.isEmpty {
            characters = database.searchCharacters(by: searchText)
        }
        
        return characters
    }
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Search and Filter Section
                SearchAndFilterSection(
                    searchText: $searchText,
                    selectedDifficulty: $selectedDifficulty
                )
                
                // Statistics Section
                StatsSection(userProgress: userProgress, database: database)
                
                // Characters Grid
                if database.isLoading {
                    Spacer()
                    ProgressView("Loading characters...")
                        .progressViewStyle(CircularProgressViewStyle())
                    Spacer()
                } else {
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
                                    onTap: {
                                        selectedCharacter = character
                                    },
                                    onSpeak: {
                                        speechSynthesizer.speak(character.character)
                                    }
                                )
                            }
                        }
                        .padding()
                    }
                }
            }
            .navigationTitle("Character Library")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: { showingWiki = true }) {
                        Image(systemName: "book.pages")
                    }
                }
            }
            .sheet(isPresented: $showingWiki) {
                WikiView()
            }
            .sheet(item: $selectedCharacter) { character in
                NavigationView {
                    CharacterDetailView(character: character, speechSynthesizer: speechSynthesizer)
                }
                .presentationBackground(Color(UIColor.systemGroupedBackground))
            }
        }
    }
}

struct SearchAndFilterSection: View {
    @Binding var searchText: String
    @Binding var selectedDifficulty: ChineseCharacter.DifficultyLevel?
    
    var body: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search characters, pinyin, or meaning", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                if !searchText.isEmpty {
                    Button(action: { searchText = "" }) {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .padding(.horizontal)
            
            // Difficulty filter
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    DifficultyFilterChip(
                        title: "All",
                        isSelected: selectedDifficulty == nil,
                        color: .gray
                    ) {
                        selectedDifficulty = nil
                    }
                    
                    ForEach(ChineseCharacter.DifficultyLevel.allCases, id: \.self) { difficulty in
                        DifficultyFilterChip(
                            title: difficulty.rawValue,
                            isSelected: selectedDifficulty == difficulty,
                            color: difficulty.color
                        ) {
                            selectedDifficulty = difficulty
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
                title: "Total",
                value: "\(database.characters.count)",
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
            HStack(spacing: 8) {
                // Difficulty
                Circle()
                    .fill(character.difficulty.color)
                    .frame(width: 8, height: 8)
                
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

#Preview {
    CharacterLibraryView()
}