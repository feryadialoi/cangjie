//
//  QuizView.swift
//  cangjie
//

import SwiftUI
import AudioToolbox

// MARK: - Quiz models

private struct QuizOption {
    let text: String
    let pinyin: String   // empty string if not applicable (meaning-type choices)
    let isCorrect: Bool
}

private struct QuizQuestion: Identifiable {
    let id = UUID()
    let cardId: UUID
    let prompt: String       // hanzi/phrase shown in prompt card
    let promptPinyin: String // pinyin shown under prompt (empty for number rule questions)
    let questionLabel: String
    let options: [QuizOption] // always 4, exactly one isCorrect == true

    var correctAnswer: String { options.first { $0.isCorrect }!.text }
}

// MARK: - QuizView

struct QuizView: View {
    let topic: LearningTopic
    let lesson: Lesson
    let onFinish: () -> Void
    @EnvironmentObject var userProgress: UserProgress
    @Environment(\.dismiss) private var dismiss

    @State private var questions: [QuizQuestion] = []
    @State private var currentIndex = 0
    @State private var selectedAnswer: String?
    @State private var isAnswered = false
    @State private var correctCount = 0
    @State private var wrongCardIds: [UUID] = []
    @State private var showResult = false

    var body: some View {
        NavigationView {
            Group {
                if showResult {
                    ResultView(
                        topic: topic, lesson: lesson,
                        score: questions.isEmpty ? 0 : Double(correctCount) / Double(questions.count),
                        wrongCardIds: wrongCardIds,
                        onDismiss: { onFinish() }
                    )
                    .environmentObject(userProgress)
                } else if currentIndex < questions.count {
                    quizContent
                } else {
                    ProgressView("Loading quiz...")
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(CJColors.paperDynamic)
                }
            }
            .navigationTitle("Quiz")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Exit") { onFinish() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear { buildQuestions() }
    }

    private var quizContent: some View {
        let question = questions[currentIndex]
        return VStack(spacing: 0) {
            // Progress bar: 3pt, vermillion
            VStack(spacing: 8) {
                HStack {
                    Text("Question \(currentIndex + 1) of \(questions.count)")
                        .font(Font.custom("Georgia", size: 12).italic())
                        .foregroundColor(CJColors.inkMuteDynamic)
                    Spacer()
                    Text("\(correctCount) correct")
                        .font(Font.custom("Georgia", size: 12).italic())
                        .foregroundColor(CJColors.mossDynamic)
                }
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(CJColors.paperDeepDynamic)
                            .frame(height: 3)
                        RoundedRectangle(cornerRadius: 1.5)
                            .fill(CJColors.vermillionDynamic)
                            .frame(width: geo.size.width * CGFloat(currentIndex + 1) / CGFloat(questions.count),
                                   height: 3)
                    }
                }
                .frame(height: 3)
            }
            .padding(.horizontal).padding(.top, 16).padding(.bottom, 12)

            ScrollView {
                VStack(spacing: 20) {
                    // Prompt card: cjCard with crosshair grid behind hanzi
                    ZStack {
                        CrosshairGrid()

                        VStack(spacing: 8) {
                            Text(question.prompt)
                                .font(CJFont.hanLarge(question.promptPinyin.isEmpty ? 28 : 52))
                                .foregroundColor(CJColors.inkDynamic)
                                .multilineTextAlignment(.center)
                            if !question.promptPinyin.isEmpty {
                                PinyinText(text: question.promptPinyin, size: 18)
                            }
                            Text(question.questionLabel)
                                .font(Font.custom("Georgia", size: 12).italic())
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(24)
                    }
                    .cjCard(cornerRadius: 16)
                    .padding(.horizontal)

                    // Options
                    VStack(spacing: 10) {
                        ForEach(question.options, id: \.text) { option in
                            AnswerButton(
                                text: option.text,
                                pinyin: option.pinyin.isEmpty ? nil : option.pinyin,
                                state: optionState(option)
                            ) {
                                guard !isAnswered else { return }
                                selectedAnswer = option.text
                                isAnswered = true
                                if option.isCorrect {
                                    correctCount += 1
                                    userProgress.markCardMastered(question.cardId, slug: topic.slug, topicId: topic.id)
                                } else {
                                    wrongCardIds.append(question.cardId)
                                }
                            }
                        }
                    }
                    .padding(.horizontal)

                    if isAnswered {
                        // Next / See Results — vermillion filled pill
                        Button(action: next) {
                            Text(currentIndex == questions.count - 1 ? "See Results →" : "Next →")
                                .font(Font.custom("Georgia", size: 16))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity).padding()
                                .background(CJColors.vermillionDynamic)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .padding(.horizontal)
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .padding(.bottom, 32)
            }
            .animation(.easeInOut(duration: 0.2), value: isAnswered)
        }
        .background(CJColors.paperDynamic)
    }

    private func optionState(_ option: QuizOption) -> AnswerButton.State {
        guard isAnswered else { return .normal }
        if option.isCorrect { return .correct }
        if option.text == selectedAnswer { return .wrong }
        return .normal
    }

    private func next() {
        if currentIndex < questions.count - 1 {
            currentIndex += 1
            selectedAnswer = nil
            isAnswered = false
        } else {
            let score = Double(correctCount) / Double(questions.count)
            userProgress.recordQuizScore(score, slug: topic.slug, topicId: topic.id)
            if score >= 0.8 {
                userProgress.markLessonComplete(lesson.id, slug: topic.slug, topicId: topic.id)
            }
            showResult = true
        }
    }

    private func buildQuestions() {
        var built: [QuizQuestion] = []

        // 1. Vocab + phrase cards → "What does this mean?" quiz
        let vocabPhraseItems: [(id: UUID, hanzi: String, pinyin: String, meaning: String)] = lesson.cards.compactMap { card in
            switch card {
            case .vocabulary(let c): return (c.id, c.simplified, c.pinyin, c.meaning)
            case .phrase(let c):     return (c.id, c.chinese, c.pinyin, c.english)
            case .numberContext:     return nil
            }
        }

        let allMeanings = vocabPhraseItems.map { $0.meaning }
        for item in vocabPhraseItems {
            let wrongMeanings = Array(allMeanings.filter { $0 != item.meaning }.shuffled().prefix(3))
            let padded = wrongMeanings + ["something else", "a place", "a feeling", "an object"]
            let distractors = Array(padded.prefix(3))

            let options: [QuizOption] = ([
                QuizOption(text: item.meaning, pinyin: "", isCorrect: true)
            ] + distractors.map {
                QuizOption(text: $0, pinyin: "", isCorrect: false)
            }).shuffled()

            built.append(QuizQuestion(
                cardId: item.id,
                prompt: item.hanzi,
                promptPinyin: item.pinyin,
                questionLabel: "What does this mean?",
                options: options))
        }

        // 2. NumberContext cards → "Which usage is correct?" quiz
        // Each contrast pair produces one question.
        // Options: the correct usage, the wrong usage from the same pair,
        // plus up to 2 wrong usages from other pairs as distractors.
        // isCorrect is set explicitly on each QuizOption — no string matching needed.
        for card in lesson.cards {
            guard case .numberContext(let nc) = card else { continue }
            for pair in nc.contrastPairs {
                let otherWrongs = nc.contrastPairs
                    .filter { $0.id != pair.id }
                    .map { QuizOption(text: $0.wrongUsage, pinyin: $0.wrongPinyin, isCorrect: false) }
                    .shuffled()
                    .prefix(2)

                let options: [QuizOption] = ([
                    QuizOption(text: pair.correctUsage, pinyin: pair.correctPinyin, isCorrect: true),
                    QuizOption(text: pair.wrongUsage,   pinyin: pair.wrongPinyin,   isCorrect: false)
                ] + otherWrongs).shuffled()

                built.append(QuizQuestion(
                    cardId: nc.id,
                    prompt: nc.rule.rawValue,
                    promptPinyin: "",
                    questionLabel: "Which usage is correct?",
                    options: options))
            }
        }

        guard !built.isEmpty else {
            // No quizable content at all — auto-pass and close
            userProgress.recordQuizScore(1.0, slug: topic.slug, topicId: topic.id)
            userProgress.markLessonComplete(lesson.id, slug: topic.slug, topicId: topic.id)
            onFinish()
            return
        }

        questions = built.shuffled()
    }
}

// MARK: - Answer button

struct AnswerButton: View {
    enum State { case normal, correct, wrong }

    let text: String
    var pinyin: String? = nil
    let state: State
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(text)
                        .font(Font.custom("Georgia", size: 16))
                        .foregroundColor(textColor)
                        .multilineTextAlignment(.leading)
                    if let py = pinyin, !py.isEmpty {
                        Text(py)
                            .font(Font.custom("Georgia", size: 12).italic())
                            .foregroundColor(state == .normal ? CJColors.inkMuteDynamic : textColor.opacity(0.7))
                    }
                }
                Spacer()
                if state == .correct {
                    Text("✓")
                        .font(Font.custom("Georgia", size: 16))
                        .foregroundColor(CJColors.mossDynamic)
                } else if state == .wrong {
                    Text("✗")
                        .font(Font.custom("Georgia", size: 16))
                        .foregroundColor(CJColors.vermillionDynamic)
                }
            }
            .padding(14)
            .background(bgColor)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(borderColor, lineWidth: state == .normal ? 0.5 : 1.5)
            )
        }
        .buttonStyle(PlainButtonStyle())
        .disabled(state != .normal)
    }

    private var textColor: Color {
        switch state {
        case .normal:  return CJColors.inkDynamic
        case .correct: return CJColors.mossDynamic
        case .wrong:   return CJColors.vermillionDynamic
        }
    }

    private var bgColor: Color {
        switch state {
        case .normal:  return CJColors.paperCardDynamic
        case .correct: return CJColors.mossBgDynamic
        case .wrong:   return CJColors.vermBgDynamic
        }
    }

    private var borderColor: Color {
        switch state {
        case .normal:  return CJColors.ruleDynamic
        case .correct: return CJColors.mossDynamic
        case .wrong:   return CJColors.vermillionDynamic
        }
    }
}

// MARK: - Result view

struct ResultView: View {
    let topic: LearningTopic
    let lesson: Lesson
    let score: Double
    let wrongCardIds: [UUID]
    let onDismiss: () -> Void
    @EnvironmentObject var userProgress: UserProgress

    private var passed: Bool { score >= 0.8 }

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                Spacer().frame(height: 24)

                // Score display — large Georgia serif
                VStack(spacing: 12) {
                    Text("\(Int(score * 100))%")
                        .font(Font.custom("Georgia", size: 72))
                        .foregroundColor(passed ? CJColors.mossDynamic : CJColors.vermillionDynamic)

                    Text(passed ? "Passed" : "Keep trying")
                        .font(Font.custom("Georgia", size: 20).italic())
                        .foregroundColor(CJColors.inkMidDynamic)
                }

                HairlineRule().padding(.horizontal, 32)

                CJSectionHeader(label: passed ? "Lesson Complete" : "Almost There", marker: "§")
                    .padding(.horizontal, 32)

                Text(passed
                     ? "You've mastered \"\(lesson.title)\". The next lesson is now unlocked."
                     : "You need 80% to pass. Review the cards and try again.")
                    .font(Font.custom("Georgia", size: 15).italic())
                    .foregroundColor(CJColors.inkMidDynamic)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)

                VStack(spacing: 12) {
                    Button(action: onDismiss) {
                        Text(passed ? "Continue" : "Back to Lessons")
                            .font(Font.custom("Georgia", size: 16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity).padding()
                            .background(CJColors.vermillionDynamic)
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                    }
                    if !passed {
                        Button(action: onDismiss) {
                            Text("Exit anyway")
                                .font(Font.custom("Georgia", size: 14).italic())
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                    }
                }
                .padding(.horizontal, 32)

                Spacer().frame(height: 32)
            }
        }
        .background(CJColors.paperDynamic)
        .onAppear { if passed { celebrate() } }
    }

    private func celebrate() {
        let haptic = UINotificationFeedbackGenerator()
        haptic.notificationOccurred(.success)
        AudioServicesPlaySystemSound(1394)
    }
}
