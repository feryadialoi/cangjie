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

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                wordHeroSection
                if !sentences.isEmpty {
                    sentencesSection
                }
                constituentCharsSection
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(CJColors.paperDynamic.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
                    .foregroundColor(CJColors.inkMidDynamic)
            }
        }
        .onAppear {
            sentences = ChineseCharacterDatabase.shared.fetchSentences(for: word.dbId)
        }
        .sheet(item: $selectedCharacter) { character in
            NavigationView {
                CharacterDetailView(character: character, speechSynthesizer: speechSynthesizer)
            }
            .presentationBackground(CJColors.paperDynamic)
        }
    }

    // MARK: - Word hero

    private var wordHeroSection: some View {
        VStack(spacing: 16) {
            // Large word with crosshair grid
            ZStack {
                CrosshairGrid()
                VStack(spacing: 6) {
                    Text(word.word)
                        .font(CJFont.hanLarge(100))
                        .foregroundColor(CJColors.inkDynamic)
                        .minimumScaleFactor(0.5)
                        .lineLimit(1)
                    if let trad = word.traditional, trad != word.word {
                        VStack(spacing: 2) {
                            Text(trad)
                                .font(CJFont.hanLarge(36))
                                .foregroundColor(CJColors.inkMuteDynamic)
                            Text("TRADITIONAL")
                                .font(.system(size: 8, weight: .semibold))
                                .kerning(1.5)
                                .foregroundColor(CJColors.inkFaintDynamic)
                        }
                    }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 180)
            .cjCard(cornerRadius: 16)

            // Pinyin
            PinyinText(text: word.pinyin, size: 26)

            // Meaning
            Text(word.meaning)
                .font(Font.custom("Georgia", size: 16).italic())
                .foregroundColor(CJColors.inkSoftDynamic)
                .multilineTextAlignment(.center)

            // HSK badge + Pronounce button
            HStack(spacing: 14) {
                HSKBadge(level: word.hskLevel)

                Button {
                    speechSynthesizer.speak(word.word)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "speaker.wave.2")
                            .font(.system(size: 13))
                        Text("Pronounce")
                            .font(.system(size: 13))
                    }
                    .foregroundColor(CJColors.inkDynamic)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.clear)
                    .clipShape(Capsule())
                    .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                }
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Sentences

    private var sentencesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            CJSectionHeader(label: "Example Sentences", marker: "Ⅰ")
                .padding(.bottom, 2)

            VStack(spacing: 0) {
                ForEach(Array(sentences.enumerated()), id: \.element.id) { index, sentence in
                    SentenceRow(sentence: sentence, speechSynthesizer: speechSynthesizer)
                    if index < sentences.count - 1 {
                        HairlineRule()
                            .padding(.leading, 4)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .cjCard(cornerRadius: 14)
    }

    // MARK: - Constituent characters

    private var constituentCharsSection: some View {
        let database = ChineseCharacterDatabase.shared
        let chars: [ChineseCharacter] = word.word.unicodeScalars.compactMap {
            database.findCharacter(String($0))
        }

        return VStack(alignment: .leading, spacing: 12) {
            CJSectionHeader(label: "Characters", marker: "Ⅱ")
                .padding(.bottom, 2)

            if chars.isEmpty {
                Text("No character data available")
                    .font(.system(size: 14))
                    .foregroundColor(CJColors.inkMuteDynamic)
                    .padding(.vertical, 8)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(chars.enumerated()), id: \.element.id) { index, character in
                        Button {
                            selectedCharacter = character
                        } label: {
                            HStack(spacing: 14) {
                                Text(character.character)
                                    .font(CJFont.hanLarge(34))
                                    .foregroundColor(CJColors.inkDynamic)
                                    .frame(width: 44, alignment: .center)

                                VStack(alignment: .leading, spacing: 3) {
                                    PinyinText(text: character.pinyin, size: 13)
                                    Text(character.meaning)
                                        .font(Font.custom("Georgia", size: 12).italic())
                                        .foregroundColor(CJColors.inkMidDynamic)
                                        .lineLimit(2)
                                }

                                Spacer()

                                HSKBadge(level: character.hskLevel)

                                Image(systemName: "chevron.right")
                                    .font(.system(size: 11))
                                    .foregroundColor(CJColors.inkFaintDynamic)
                            }
                            .padding(.vertical, 12)
                            .padding(.horizontal, 4)
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(PlainButtonStyle())

                        if index < chars.count - 1 {
                            HairlineRule()
                                .padding(.leading, 58)
                        }
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .cjCard(cornerRadius: 14)
    }
}

// MARK: - Sentence row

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
        HStack(alignment: .top, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(sentence.chinese)
                    .font(CJFont.hanSmall(17))
                    .foregroundColor(CJColors.inkDynamic)
                    .multilineTextAlignment(.leading)
                if !pinyin.isEmpty {
                    PinyinText(text: pinyin, size: 12)
                        .multilineTextAlignment(.leading)
                }
                Text(sentence.english)
                    .font(Font.custom("Georgia", size: 12).italic())
                    .foregroundColor(CJColors.inkMidDynamic)
                    .multilineTextAlignment(.leading)
            }
            Spacer()
            Button { speechSynthesizer.speak(sentence.chinese) } label: {
                HStack(spacing: 4) {
                    Image(systemName: "speaker.wave.1")
                        .font(.system(size: 12))
                }
                .foregroundColor(CJColors.inkMuteDynamic)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.clear)
                .clipShape(Capsule())
                .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
            }
            .padding(.top, 2)
        }
        .padding(.vertical, 10)
        .padding(.horizontal, 4)
        .contentShape(Rectangle())
    }
}
