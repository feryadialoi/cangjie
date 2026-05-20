//
//  ListeningView.swift
//  cangjie
//
//  Listening comprehension — hear TTS, pick the correct hanzi from 4 options.
//

import SwiftUI

// MARK: - Entry / level picker

struct ListeningView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var db = ChineseCharacterDatabase.shared
    @State private var selectedLevel: Int? = nil
    @State private var isDrilling = false

    private let levels = [1, 2, 3, 4, 5, 6]

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()
                VStack(spacing: 0) {
                    // Header
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Listening")
                            .font(Font.custom("Georgia", size: 34))
                            .foregroundColor(CJColors.inkDynamic)
                        Text("Hear the word — find the character")
                            .font(Font.custom("Georgia", size: 14).italic())
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.top, 12)
                    .padding(.bottom, 20)

                    HairlineRule()

                    ScrollView {
                        VStack(spacing: 10) {
                            ForEach(levels, id: \.self) { level in
                                let count = db.characters.filter { $0.hskLevel == level }.count
                                ListeningLevelRow(level: level, count: count, isSelected: selectedLevel == level) {
                                    selectedLevel = level
                                }
                            }
                            let total = db.characters.count
                            ListeningLevelRow(level: 0, count: total, isSelected: selectedLevel == 0) {
                                selectedLevel = 0
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 40)
                    }

                    Button {
                        isDrilling = true
                    } label: {
                        Text("Start Listening")
                            .font(Font.custom("Georgia", size: 16))
                            .foregroundColor(CJColors.paperDynamic)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(selectedLevel != nil ? CJColors.vermillionDynamic : CJColors.inkFaintDynamic)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                    }
                    .disabled(selectedLevel == nil)
                    .padding(.horizontal, 20)
                    .padding(.bottom, 20)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancel") { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .fullScreenCover(isPresented: $isDrilling) {
                if let level = selectedLevel {
                    let pool = level == 0
                        ? db.characters.shuffled()
                        : db.characters.filter { $0.hskLevel == level }.shuffled()
                    ListeningDrillView(pool: pool, levelLabel: level == 0 ? "All HSK" : "HSK \(level)")
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Level picker row (reuses same neutral style as flashcard)

private struct ListeningLevelRow: View {
    let level: Int
    let count: Int
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(isSelected ? CJColors.vermBgDynamic : CJColors.paperDeepDynamic)
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(isSelected ? CJColors.vermillionDynamic.opacity(0.4) : Color.clear, lineWidth: 0.5)
                        )
                    Text(level == 0 ? "全" : "\(level)")
                        .font(CJFont.hanLarge(level == 0 ? 18 : 22))
                        .foregroundColor(isSelected ? CJColors.vermillionDynamic : CJColors.inkMidDynamic)
                }
                .frame(width: 44, height: 44)

                VStack(alignment: .leading, spacing: 2) {
                    Text(level == 0 ? "All Levels" : "HSK \(level)")
                        .font(Font.custom("Georgia", size: 16))
                        .foregroundColor(CJColors.inkDynamic)
                    Text("\(count) characters")
                        .font(.system(size: 12))
                        .foregroundColor(CJColors.inkMuteDynamic)
                }

                Spacer()

                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 20))
                    .foregroundColor(isSelected ? CJColors.vermillionDynamic : CJColors.inkFaintDynamic)
            }
            .padding(14)
            .cjCard(cornerRadius: 12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Drill question model

private struct ListeningQuestion {
    let correct: ChineseCharacter
    let options: [ChineseCharacter]  // 4 options, shuffled, correct included
}

// MARK: - Drill session

struct ListeningDrillView: View {
    let pool: [ChineseCharacter]
    let levelLabel: String

    @Environment(\.dismiss) private var dismiss
    @StateObject private var speech = ChineseSpeechSynthesizer()

    @State private var questions: [ListeningQuestion] = []
    @State private var currentIndex = 0
    @State private var selectedOption: ChineseCharacter? = nil
    @State private var isDone = false
    @State private var correctCount = 0

    private var current: ListeningQuestion? {
        questions.indices.contains(currentIndex) ? questions[currentIndex] : nil
    }

    var body: some View {
        ZStack {
            CJColors.paperDynamic.ignoresSafeArea()

            if isDone {
                doneView
            } else if let q = current {
                VStack(spacing: 0) {
                    // Top bar
                    HStack {
                        Button("Exit") { dismiss() }
                            .font(Font.custom("Georgia", size: 15))
                            .foregroundColor(CJColors.inkMidDynamic)
                        Spacer()
                        Text("\(currentIndex + 1) / \(questions.count)")
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(CJColors.inkMuteDynamic)
                        Spacer()
                        Text(levelLabel)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundColor(CJColors.vermillionDynamic)
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
                    .padding(.bottom, 12)

                    // Progress bar
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Rectangle().fill(CJColors.paperDeepDynamic).frame(height: 3)
                            Rectangle()
                                .fill(CJColors.vermillionDynamic)
                                .frame(width: questions.isEmpty ? 0 : geo.size.width * CGFloat(currentIndex) / CGFloat(questions.count), height: 3)
                        }
                    }
                    .frame(height: 3)

                    Spacer()

                    // Speaker prompt
                    VStack(spacing: 20) {
                        Text("Which character did you hear?")
                            .font(Font.custom("Georgia", size: 16).italic())
                            .foregroundColor(CJColors.inkMuteDynamic)

                        // Big speaker button
                        Button {
                            speech.speak(q.correct.character)
                        } label: {
                            ZStack {
                                Circle()
                                    .fill(CJColors.paperCardDynamic)
                                    .overlay(Circle().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                                    .shadow(color: CJColors.inkDynamic.opacity(0.06), radius: 8)
                                Image(systemName: "speaker.wave.3")
                                    .font(.system(size: 36, weight: .ultraLight))
                                    .foregroundColor(CJColors.vermillionDynamic)
                            }
                            .frame(width: 100, height: 100)
                        }

                        Text("Tap to hear again")
                            .font(.system(size: 11))
                            .foregroundColor(CJColors.inkFaintDynamic)
                    }

                    Spacer()

                    // 4 options grid
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                        ForEach(q.options, id: \.id) { option in
                            OptionButton(
                                character: option,
                                selectedOption: selectedOption,
                                correctCharacter: q.correct
                            ) {
                                guard selectedOption == nil else { return }
                                selectedOption = option
                                if option.id == q.correct.id { correctCount += 1 }
                                // Auto-advance after short delay
                                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                                    advance()
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
                }
                .onAppear {
                    // Auto-speak on each new question
                    speech.speak(q.correct.character)
                }
                .onChange(of: currentIndex) { _ in
                    if let q = current {
                        speech.speak(q.correct.character)
                    }
                }
            }
        }
        .onAppear { buildQuestions() }
    }

    // MARK: - Option button

    private struct OptionButton: View {
        let character: ChineseCharacter
        let selectedOption: ChineseCharacter?
        let correctCharacter: ChineseCharacter
        let onTap: () -> Void

        private var isSelected: Bool { selectedOption?.id == character.id }
        private var isCorrect: Bool { character.id == correctCharacter.id }
        private var isRevealed: Bool { selectedOption != nil }

        private var bgColor: Color {
            guard isRevealed else { return CJColors.paperCardDynamic }
            if isCorrect { return CJColors.mossBgDynamic }
            if isSelected { return CJColors.vermBgDynamic }
            return CJColors.paperCardDynamic
        }

        private var borderColor: Color {
            guard isRevealed else { return CJColors.ruleDynamic }
            if isCorrect { return CJColors.mossDynamic }
            if isSelected { return CJColors.vermillionDynamic }
            return CJColors.ruleDynamic
        }

        private var textColor: Color {
            guard isRevealed else { return CJColors.inkDynamic }
            if isCorrect { return CJColors.mossDynamic }
            if isSelected { return CJColors.vermillionDynamic }
            return CJColors.inkFaintDynamic
        }

        var body: some View {
            Button(action: onTap) {
                VStack(spacing: 4) {
                    Text(character.character)
                        .font(CJFont.hanLarge(44))
                        .foregroundColor(textColor)
                    Text(character.pinyin)
                        .font(.system(size: 11))
                        .foregroundColor(textColor.opacity(0.7))
                        .opacity(isRevealed ? 1 : 0)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
                .background(bgColor)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .overlay(RoundedRectangle(cornerRadius: 14).strokeBorder(borderColor, lineWidth: isRevealed && (isCorrect || isSelected) ? 1 : 0.5))
                .animation(.easeInOut(duration: 0.2), value: isRevealed)
            }
            .buttonStyle(PlainButtonStyle())
            .disabled(isRevealed)
        }
    }

    // MARK: - Done view

    private var doneView: some View {
        VStack(spacing: 24) {
            Spacer()
            SealStamp(hanzi: "完", size: 72)
            VStack(spacing: 8) {
                Text("Session complete")
                    .font(Font.custom("Georgia", size: 28))
                    .foregroundColor(CJColors.inkDynamic)
                Text("\(correctCount) of \(questions.count) correct")
                    .font(Font.custom("Georgia", size: 15).italic())
                    .foregroundColor(CJColors.inkMuteDynamic)
            }
            Button("Done") { dismiss() }
                .font(Font.custom("Georgia", size: 15))
                .foregroundColor(CJColors.paperDynamic)
                .padding(.horizontal, 32)
                .padding(.vertical, 12)
                .background(CJColors.vermillionDynamic)
                .clipShape(Capsule())
            Spacer()
        }
    }

    // MARK: - Helpers

    private func buildQuestions() {
        guard pool.count >= 4 else { return }
        // Build up to 20 questions
        let targets = Array(pool.prefix(20))
        questions = targets.map { correct in
            var distractors = pool.filter { $0.id != correct.id }.shuffled().prefix(3)
            let options = ([correct] + distractors).shuffled()
            return ListeningQuestion(correct: correct, options: options)
        }
    }

    private func advance() {
        withAnimation(.easeInOut(duration: 0.2)) {
            selectedOption = nil
            if currentIndex + 1 < questions.count {
                currentIndex += 1
            } else {
                isDone = true
            }
        }
    }
}
