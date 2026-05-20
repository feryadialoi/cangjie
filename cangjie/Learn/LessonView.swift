//
//  LessonView.swift
//  cangjie
//

import SwiftUI

struct LessonView: View {
    let topic: LearningTopic
    let lesson: Lesson
    @EnvironmentObject var userProgress: UserProgress
    @Environment(\.dismiss) private var dismiss

    @State private var currentIndex = 0
    @State private var showingQuiz = false
    @State private var cardOffset: CGFloat = 0
    @State private var cardOpacity: Double = 1

    private var progress: Double {
        guard !lesson.cards.isEmpty else { return 1 }
        return Double(currentIndex + 1) / Double(lesson.cards.count)
    }

    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Progress bar: 3pt, vermillion tint, paperDeep track
                VStack(spacing: 8) {
                    HStack {
                        Text(lesson.title)
                            .font(Font.custom("Georgia", size: 15))
                            .foregroundColor(CJColors.inkDynamic)
                        Spacer()
                        Text("\(currentIndex + 1)/\(lesson.cards.count)")
                            .font(.caption)
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 1.5)
                                .fill(CJColors.paperDeepDynamic)
                                .frame(height: 3)
                            RoundedRectangle(cornerRadius: 1.5)
                                .fill(CJColors.vermillionDynamic)
                                .frame(width: geo.size.width * CGFloat(progress), height: 3)
                                .animation(.easeInOut, value: progress)
                        }
                    }
                    .frame(height: 3)
                }
                .padding(.horizontal).padding(.top, 12).padding(.bottom, 8)

                if currentIndex < lesson.cards.count {
                    // Card — scrollable so long content (NumberContextCard) isn't clipped
                    ScrollView {
                        CardHostView(card: lesson.cards[currentIndex], topicColor: topic.color)
                            .offset(x: cardOffset)
                            .opacity(cardOpacity)
                            .padding(.horizontal)
                            .padding(.top, 8)
                            .padding(.bottom, 16)
                    }

                    // Navigation controls
                    HStack(spacing: 12) {
                        // Previous — ghost pill with hairline border
                        Button(action: goBack) {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundColor(currentIndex > 0 ? CJColors.inkMidDynamic : CJColors.inkFaintDynamic)
                                .frame(width: 48, height: 48)
                                .background(CJColors.paperCardDynamic)
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                                )
                        }
                        .disabled(currentIndex == 0)

                        // Got it / Finish — vermillion filled pill
                        Button(action: advance) {
                            Text(currentIndex == lesson.cards.count - 1 ? "Finish Study" : "Got it →")
                                .font(Font.custom("Georgia", size: 16))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(CJColors.vermillionDynamic)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(.horizontal).padding(.bottom, 24)
                }
            }
            .background(CJColors.paperDynamic)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Exit") { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .fullScreenCover(isPresented: $showingQuiz) {
                QuizView(topic: topic, lesson: lesson, onFinish: { dismiss() })
                    .environmentObject(userProgress)
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            // Mark cards as seen
            for card in lesson.cards {
                userProgress.markCardSeen(card.id, slug: topic.slug, topicId: topic.id)
            }
            // Auto-add vocab characters from this lesson to SRS
            let srs = SRSStore.shared
            for card in lesson.cards {
                if case .vocabulary(let v) = card {
                    srs.addCard(for: v.simplified)
                }
            }
        }
    }

    private func goBack() {
        guard currentIndex > 0 else { return }
        withAnimation(.easeInOut(duration: 0.2)) {
            cardOffset = UIScreen.main.bounds.width * 0.3
            cardOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            currentIndex -= 1
            cardOffset = -UIScreen.main.bounds.width * 0.3
            withAnimation(.easeInOut(duration: 0.2)) {
                cardOffset = 0
                cardOpacity = 1
            }
        }
    }

    private func advance() {
        withAnimation(.easeInOut(duration: 0.2)) {
            cardOffset = -UIScreen.main.bounds.width * 0.3
            cardOpacity = 0
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            if currentIndex < lesson.cards.count - 1 {
                currentIndex += 1
                cardOffset = UIScreen.main.bounds.width * 0.3
                withAnimation(.easeInOut(duration: 0.2)) {
                    cardOffset = 0
                    cardOpacity = 1
                }
            } else {
                showingQuiz = true
            }
        }
    }
}

// MARK: - Card host

struct CardHostView: View {
    let card: LearningCard
    let topicColor: Color  // kept for API compatibility, no longer used in cards

    var body: some View {
        switch card {
        case .vocabulary(let c):    VocabCardView(card: c)
        case .phrase(let c):        PhraseCardView(card: c)
        case .numberContext(let c): NumberContextCardView(card: c)
        }
    }
}

// MARK: - Vocab card view

struct VocabCardView: View {
    let card: VocabCard
    @StateObject private var speech = ChineseSpeechSynthesizer()
    @State private var showExample = false

    var body: some View {
        VStack(spacing: 0) {
            // Character display area
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(CJColors.paperDeepDynamic)
                    .frame(height: 160)
                CrosshairGrid().opacity(0.5)
                Text(card.simplified)
                    .font(CJFont.hanLarge(100))
                    .foregroundColor(CJColors.inkDynamic)
            }

            VStack(spacing: 12) {
                // Pinyin + meaning + POS
                VStack(spacing: 4) {
                    if let trad = card.traditional {
                        HStack(alignment: .lastTextBaseline, spacing: 8) {
                            PinyinText(text: card.pinyin, size: 22)
                            Text("· \(trad)")
                                .font(CJFont.hanLarge(18))
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                    } else {
                        PinyinText(text: card.pinyin, size: 22)
                    }
                    Text(card.meaning)
                        .font(Font.custom("Georgia", size: 16).italic())
                        .foregroundColor(CJColors.inkSoftDynamic)
                    Text(card.partOfSpeech.rawValue.uppercased())
                        .font(.system(size: 9, weight: .semibold))
                        .kerning(1.5)
                        .foregroundColor(CJColors.inkMuteDynamic)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(CJColors.paperDeepDynamic)
                        .clipShape(Capsule())
                        .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                }

                // Speak button
                Button { speech.speak(card.simplified) } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "speaker.wave.2")
                            .font(.system(size: 13))
                        Text("Pronounce")
                            .font(Font.custom("Georgia", size: 14))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20).padding(.vertical, 10)
                    .background(CJColors.vermillionDynamic).clipShape(Capsule())
                }

                HairlineRule()

                // Example sentence toggle
                Button { withAnimation { showExample.toggle() } } label: {
                    HStack {
                        Text("Example sentence")
                            .font(Font.custom("Georgia", size: 13))
                            .foregroundColor(CJColors.inkMidDynamic)
                        Image(systemName: showExample ? "chevron.up" : "chevron.down")
                            .font(.caption2)
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }
                }

                if showExample {
                    HStack(alignment: .top) {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(card.exampleSentence)
                                .font(CJFont.hanSmall(16))
                                .foregroundColor(CJColors.inkDynamic)
                            PinyinText(text: card.examplePinyin, size: 12)
                            Text(card.exampleMeaning)
                                .font(Font.custom("Georgia", size: 12).italic())
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                        Spacer()
                        SpeakerButton(action: { speech.speak(card.exampleSentence) }, size: 28)
                    }
                    .padding(10)
                    .background(CJColors.paperDeepDynamic)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(16)
        }
        .cjCard(cornerRadius: 20)
    }
}

// MARK: - Phrase card view

struct PhraseCardView: View {
    let card: PhraseCard
    @StateObject private var speech = ChineseSpeechSynthesizer()
    @State private var showBreakdown = false

    var body: some View {
        VStack(spacing: 0) {
            // Scenario header — paper tones, no topic color
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(CJColors.paperDeepDynamic)
                    .frame(height: 88)
                HStack(spacing: 12) {
                    VStack(alignment: .leading, spacing: 3) {
                        Text(card.scenario.rawValue.uppercased())
                            .font(.system(size: 9, weight: .semibold))
                            .kerning(2)
                            .foregroundColor(CJColors.inkMuteDynamic)
                        Text(card.formalityLevel.rawValue)
                            .font(Font.custom("Georgia", size: 13).italic())
                            .foregroundColor(CJColors.inkMidDynamic)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
            }

            VStack(spacing: 14) {
                // Main phrase
                VStack(spacing: 6) {
                    Text(card.chinese)
                        .font(CJFont.hanLarge(30))
                        .foregroundColor(CJColors.inkDynamic)
                        .multilineTextAlignment(.center)
                    PinyinText(text: card.pinyin, size: 15)
                        .multilineTextAlignment(.center)
                    Text(card.english)
                        .font(Font.custom("Georgia", size: 15).italic())
                        .foregroundColor(CJColors.inkSoftDynamic)
                        .multilineTextAlignment(.center)
                }

                // Speak
                Button { speech.speak(card.chinese) } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "speaker.wave.2")
                            .font(.system(size: 13))
                        Text("Hear it")
                            .font(Font.custom("Georgia", size: 14))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 20).padding(.vertical, 10)
                    .background(CJColors.vermillionDynamic).clipShape(Capsule())
                }

                if !card.wordBreakdown.isEmpty {
                    HairlineRule()
                    Button { withAnimation { showBreakdown.toggle() } } label: {
                        HStack {
                            Text("Word by word")
                                .font(Font.custom("Georgia", size: 13))
                                .foregroundColor(CJColors.inkMidDynamic)
                            Image(systemName: showBreakdown ? "chevron.up" : "chevron.down")
                                .font(.caption2).foregroundColor(CJColors.inkMuteDynamic)
                        }
                    }

                    if showBreakdown {
                        VStack(spacing: 6) {
                            ForEach(card.wordBreakdown) { chunk in
                                HStack {
                                    Text(chunk.text)
                                        .font(CJFont.hanSmall(15))
                                        .foregroundColor(CJColors.inkDynamic)
                                        .frame(minWidth: 60, alignment: .leading)
                                    PinyinText(text: chunk.pinyin, size: 12)
                                        .frame(minWidth: 80, alignment: .leading)
                                    Text(chunk.meaning)
                                        .font(Font.custom("Georgia", size: 12).italic())
                                        .foregroundColor(CJColors.inkMuteDynamic)
                                    Spacer()
                                }
                                .padding(.horizontal, 10).padding(.vertical, 6)
                                .background(CJColors.paperDeepDynamic)
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                                .overlay(RoundedRectangle(cornerRadius: 6).strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                            }
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }

                if let note = card.usageNote {
                    HStack(alignment: .top, spacing: 8) {
                        Text("※")
                            .font(Font.custom("Georgia", size: 13))
                            .foregroundColor(CJColors.vermillionDynamic)
                        Text(note)
                            .font(Font.custom("Georgia", size: 13).italic())
                            .foregroundColor(CJColors.inkMidDynamic)
                    }
                    .padding(10)
                    .background(CJColors.paperDeepDynamic)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                }
            }
            .padding(16)
        }
        .cjCard(cornerRadius: 20)
    }
}

// MARK: - Number context card view

struct NumberContextCardView: View {
    let card: NumberContextCard
    @StateObject private var speech = ChineseSpeechSynthesizer()

    var body: some View {
        VStack(spacing: 0) {
            // Rule header — paper tones only
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(CJColors.paperDeepDynamic)
                    .frame(height: 80)
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("RULE".uppercased())
                            .font(.system(size: 9, weight: .semibold))
                            .kerning(2)
                            .foregroundColor(CJColors.inkMuteDynamic)
                        Text(card.rule.rawValue)
                            .font(Font.custom("Georgia", size: 15))
                            .foregroundColor(CJColors.inkDynamic)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
            }

            VStack(alignment: .leading, spacing: 14) {
                Text(card.explanation)
                    .font(Font.custom("Georgia", size: 15).italic())
                    .foregroundColor(CJColors.inkSoftDynamic)

                if !card.contrastPairs.isEmpty {
                    Text("COMPARE")
                        .font(.system(size: 9, weight: .semibold))
                        .kerning(2)
                        .foregroundColor(CJColors.inkMuteDynamic)
                    ForEach(card.contrastPairs) { pair in
                        HStack(spacing: 10) {
                            // Correct
                            VStack(spacing: 4) {
                                Button { speech.speak(pair.correctUsage) } label: {
                                    Text(pair.correctUsage)
                                        .font(.headline).fontWeight(.semibold)
                                        .foregroundColor(CJColors.inkDynamic)
                                }
                                Text(pair.correctPinyin)
                                    .font(.caption2)
                                    .foregroundColor(CJColors.mossDynamic)
                                Text(pair.correctNote)
                                    .font(.caption2)
                                    .foregroundColor(CJColors.mossDynamic)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(CJColors.mossBgDynamic)
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                            // Wrong
                            VStack(spacing: 4) {
                                Text(pair.wrongUsage)
                                    .font(.headline).fontWeight(.semibold)
                                    .foregroundColor(CJColors.inkMuteDynamic)
                                Text(pair.wrongNote)
                                    .font(.caption2)
                                    .foregroundColor(CJColors.vermillionDynamic)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(CJColors.vermBgDynamic)
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }

                if !card.examples.isEmpty {
                    HairlineRule()
                    Text("EXAMPLES")
                        .font(.system(size: 9, weight: .semibold))
                        .kerning(2)
                        .foregroundColor(CJColors.inkMuteDynamic)
                    ForEach(card.examples) { example in
                        HStack(alignment: .top, spacing: 10) {
                            Button { speech.speak(example.chinese) } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(example.chinese)
                                        .font(.subheadline).fontWeight(.medium)
                                        .foregroundColor(CJColors.inkDynamic)
                                    PinyinText(text: example.pinyin, size: 12)
                                }
                            }
                            .frame(minWidth: 100, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(example.english)
                                    .font(.caption)
                                    .foregroundColor(CJColors.inkMuteDynamic)
                                if !example.context.isEmpty {
                                    Text(example.context)
                                        .font(.caption2)
                                        .foregroundColor(CJColors.inkFaintDynamic)
                                        .italic()
                                }
                            }
                            Spacer()
                        }
                        .padding(.vertical, 4)
                    }
                }
            }
            .padding(16)
        }
        .cjCard(cornerRadius: 20)
    }
}
