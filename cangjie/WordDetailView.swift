//
//  WordDetailView.swift
//  cangjie
//

import SwiftUI

struct WordDetailView: View {
    let word: ChineseWord
    let speechSynthesizer: ChineseSpeechSynthesizer
    @Environment(\.dismiss) private var dismiss
    @State private var selectedCharacter: ChineseCharacter?
    @State private var sentences: [WordSentence] = []

    private let hskColors: [Int: Color] = [
        1: .green, 2: .blue, 3: .orange, 4: .red, 5: .purple, 6: .pink, 7: .brown
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                wordDisplaySection
                infoSection
                if !sentences.isEmpty {
                    sentencesSection
                }
                constituentCharsSection
            }
            .padding()
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle("Word Detail")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
        .onAppear {
            sentences = ChineseCharacterDatabase.shared.fetchSentences(for: word.dbId)
        }
        .sheet(item: $selectedCharacter) { character in
            NavigationView {
                CharacterDetailView(character: character, speechSynthesizer: speechSynthesizer)
            }
            .presentationBackground(Color(UIColor.systemGroupedBackground))
        }
    }

    // MARK: - Word display

    private var wordDisplaySection: some View {
        VStack(spacing: 14) {
            VStack(spacing: 4) {
                Text(word.word)
                    .font(.system(size: 80, weight: .light, design: .serif))
                    .foregroundColor(.primary)
                if let trad = word.traditional, trad != word.word {
                    Text("(\(trad))")
                        .font(.system(size: 28, weight: .light, design: .serif))
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 24)
            .background(Color(UIColor.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            VStack(spacing: 6) {
                Text(word.pinyin)
                    .font(.title2).fontWeight(.semibold)
                    .foregroundColor(.blue)
                Text(word.meaning)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }

            // Speak button
            Button {
                speechSynthesizer.speak(word.word)
            } label: {
                Label("Pronounce", systemImage: "play.circle.fill")
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 10)
                    .background(Color.blue)
                    .clipShape(Capsule())
            }

            // HSK badge
            Text("HSK \(word.hskLevel)")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(hskColors[word.hskLevel] ?? .gray)
                .padding(.horizontal, 14)
                .padding(.vertical, 5)
                .background((hskColors[word.hskLevel] ?? .gray).opacity(0.15))
                .clipShape(Capsule())
        }
    }

    // MARK: - Info

    private var infoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Word Information")
                .font(.headline).fontWeight(.semibold)

            HStack {
                Text("HSK Level").foregroundColor(.secondary).fontWeight(.medium)
                Spacer()
                Text("HSK \(word.hskLevel)").fontWeight(.semibold)
            }
            .font(.subheadline)

            HStack {
                Text("Characters").foregroundColor(.secondary).fontWeight(.medium)
                Spacer()
                Text("\(word.word.count)").fontWeight(.semibold)
            }
            .font(.subheadline)

            if let trad = word.traditional, trad != word.word {
                HStack {
                    Text("Traditional").foregroundColor(.secondary).fontWeight(.medium)
                    Spacer()
                    Text(trad).fontWeight(.semibold)
                        .font(.system(.subheadline, design: .serif))
                }
                .font(.subheadline)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Sentences

    private var sentencesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Example Sentences")
                .font(.headline).fontWeight(.semibold)

            VStack(spacing: 10) {
                ForEach(sentences) { sentence in
                    SentenceRow(sentence: sentence, speechSynthesizer: speechSynthesizer)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    // MARK: - Constituent characters

    private var constituentCharsSection: some View {
        let database = ChineseCharacterDatabase.shared
        let chars: [ChineseCharacter] = word.word.unicodeScalars.compactMap {
            database.findCharacter(String($0))
        }

        return VStack(alignment: .leading, spacing: 12) {
            Text("Characters")
                .font(.headline).fontWeight(.semibold)

            if chars.isEmpty {
                Text("No character data available")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            } else {
                VStack(spacing: 10) {
                    ForEach(chars) { character in
                        Button {
                            selectedCharacter = character
                        } label: {
                            HStack(spacing: 16) {
                                Text(character.character)
                                    .font(.system(size: 36, weight: .light, design: .serif))
                                    .foregroundColor(.primary)
                                    .frame(width: 44)

                                VStack(alignment: .leading, spacing: 2) {
                                    Text(character.pinyin)
                                        .font(.subheadline).fontWeight(.semibold)
                                        .foregroundColor(.blue)
                                    Text(character.meaning)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                        .lineLimit(2)
                                }

                                Spacer()

                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                            .background(Color(UIColor.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

// MARK: - Sentence row with per-character pinyin lookup

private struct SentenceRow: View {
    let sentence: WordSentence
    let speechSynthesizer: ChineseSpeechSynthesizer
    private let database = ChineseCharacterDatabase.shared

    private var pinyin: String {
        sentence.chinese.unicodeScalars.compactMap { scalar in
            database.findCharacter(String(scalar))?.pinyin
        }.joined(separator: " ")
    }

    var body: some View {
        Button { speechSynthesizer.speak(sentence.chinese) } label: {
            HStack(alignment: .top, spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(sentence.chinese)
                        .font(.body).fontWeight(.medium)
                        .foregroundColor(.primary)
                        .multilineTextAlignment(.leading)
                    if !pinyin.isEmpty {
                        Text(pinyin)
                            .font(.caption)
                            .foregroundColor(.blue)
                            .multilineTextAlignment(.leading)
                    }
                    Text(sentence.english)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.leading)
                }
                Spacer()
                Image(systemName: "speaker.wave.2")
                    .font(.caption)
                    .foregroundColor(.blue.opacity(0.5))
                    .padding(.top, 2)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.blue.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Color.blue.opacity(0.2)))
        }
        .buttonStyle(PlainButtonStyle())
    }
}
