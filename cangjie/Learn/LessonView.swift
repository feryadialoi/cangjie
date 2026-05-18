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
                // Progress bar
                VStack(spacing: 8) {
                    HStack {
                        Text(lesson.title)
                            .font(.subheadline).fontWeight(.semibold)
                        Spacer()
                        Text("\(currentIndex + 1)/\(lesson.cards.count)")
                            .font(.caption).foregroundColor(.secondary)
                    }
                    ProgressView(value: progress)
                        .tint(topic.color)
                        .scaleEffect(y: 1.5)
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
                        // Previous
                        Button(action: goBack) {
                            Image(systemName: "chevron.left")
                                .font(.headline)
                                .foregroundColor(currentIndex > 0 ? topic.color : Color.gray.opacity(0.3))
                                .frame(width: 48, height: 48)
                                .background(Color(UIColor.systemBackground))
                                .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(currentIndex == 0)

                        // Got it / Finish
                        Button(action: advance) {
                            Text(currentIndex == lesson.cards.count - 1 ? "Finish Study" : "Got it →")
                                .font(.headline)
                                .foregroundColor(.white)
                            
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(topic.color)
                                .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                    }
                    .padding(.horizontal).padding(.bottom, 24)
                }
            }
            .background(Color(UIColor.systemGroupedBackground))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Exit") { dismiss() }
                        .foregroundColor(topic.color)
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
    let topicColor: Color

    var body: some View {
        switch card {
        case .vocabulary(let c):    VocabCardView(card: c, color: topicColor)
        case .phrase(let c):        PhraseCardView(card: c, color: topicColor)
        case .numberContext(let c): NumberContextCardView(card: c, color: topicColor)
        }
    }
}

// MARK: - Vocab card view

struct VocabCardView: View {
    let card: VocabCard
    let color: Color
    @StateObject private var speech = ChineseSpeechSynthesizer()
    @State private var showExample = false

    var body: some View {
        VStack(spacing: 0) {
            // Image / emoji area
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(0.1))
                    .frame(height: 160)
                if let sf = card.sfSymbol {
                    Image(systemName: sf)
                        .font(.system(size: 72))
                        .foregroundColor(color.opacity(0.7))
                } else {
                    Text(card.emoji)
                        .font(.system(size: 80))
                }
            }

            VStack(spacing: 12) {
                // Character + traditional
                VStack(spacing: 2) {
                    HStack(alignment: .lastTextBaseline, spacing: 8) {
                        Text(card.simplified)
                            .font(.system(size: 56, weight: .light, design: .serif))
                        if let trad = card.traditional {
                            Text("(\(trad))")
                                .font(.system(size: 24, weight: .light, design: .serif))
                                .foregroundColor(.secondary)
                        }
                    }
                    Text(card.pinyin)
                        .font(.title3).fontWeight(.medium).foregroundColor(color)
                    Text(card.meaning)
                        .font(.subheadline).foregroundColor(.secondary)
                    Text(card.partOfSpeech.rawValue)
                        .font(.caption2).foregroundColor(.white)
                        .padding(.horizontal, 8).padding(.vertical, 3)
                        .background(color.opacity(0.6)).clipShape(Capsule())
                }

                // Speak button
                Button {
                    speech.speak(card.simplified)
                } label: {
                    Label("Pronounce", systemImage: "speaker.wave.2.fill")
                        .font(.subheadline).fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20).padding(.vertical, 10)
                        .background(color).clipShape(Capsule())
                }

                Divider()

                // Example sentence toggle
                Button {
                    withAnimation { showExample.toggle() }
                } label: {
                    HStack {
                        Text("Example")
                            .font(.caption).fontWeight(.semibold).foregroundColor(color)
                        Image(systemName: showExample ? "chevron.up" : "chevron.down")
                            .font(.caption2).foregroundColor(color)
                    }
                }

                if showExample {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack(alignment: .center) {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(card.exampleSentence)
                                    .font(.subheadline).fontWeight(.medium)
                                Text(card.examplePinyin)
                                    .font(.caption).foregroundColor(color)
                                Text(card.exampleMeaning)
                                    .font(.caption).foregroundColor(.secondary)
                            }
                            Spacer()
                            Button { speech.speak(card.exampleSentence) } label: {
                                Image(systemName: "speaker.wave.2.fill")
                                    .font(.subheadline)
                                    .foregroundColor(color)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(10)
                    .background(color.opacity(0.06))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
            }
            .padding(16)
        }
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.07), radius: 10, x: 0, y: 4)
    }
}

// MARK: - Phrase card view

struct PhraseCardView: View {
    let card: PhraseCard
    let color: Color
    @StateObject private var speech = ChineseSpeechSynthesizer()
    @State private var showBreakdown = false

    var body: some View {
        VStack(spacing: 0) {
            // Scenario header
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(0.1))
                    .frame(height: 100)
                HStack(spacing: 12) {
                    Text(card.emoji).font(.system(size: 50))
                    VStack(alignment: .leading, spacing: 2) {
                        Text(card.scenario.rawValue)
                            .font(.caption).fontWeight(.semibold).foregroundColor(color)
                        Text(card.formalityLevel.rawValue)
                            .font(.caption2).foregroundColor(.secondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
            }

            VStack(spacing: 14) {
                // Main phrase
                VStack(spacing: 6) {
                    Text(card.chinese)
                        .font(.system(size: 28, weight: .medium, design: .serif))
                        .multilineTextAlignment(.center)
                    Text(card.pinyin)
                        .font(.subheadline).foregroundColor(color)
                        .multilineTextAlignment(.center)
                    Text(card.english)
                        .font(.subheadline).foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .italic()
                }

                // Speak
                Button { speech.speak(card.chinese) } label: {
                    Label("Hear it", systemImage: "speaker.wave.2.fill")
                        .font(.subheadline).fontWeight(.medium)
                        .foregroundColor(.white)
                        .padding(.horizontal, 20).padding(.vertical, 10)
                        .background(color).clipShape(Capsule())
                }

                if !card.wordBreakdown.isEmpty {
                    Divider()
                    Button { withAnimation { showBreakdown.toggle() } } label: {
                        HStack {
                            Text("Word by word")
                                .font(.caption).fontWeight(.semibold).foregroundColor(color)
                            Image(systemName: showBreakdown ? "chevron.up" : "chevron.down")
                                .font(.caption2).foregroundColor(color)
                        }
                    }

                    if showBreakdown {
                        VStack(spacing: 6) {
                            ForEach(card.wordBreakdown) { chunk in
                                HStack {
                                    Text(chunk.text)
                                        .font(.subheadline).fontWeight(.semibold)
                                        .foregroundColor(color)
                                        .frame(minWidth: 60, alignment: .leading)
                                    Text(chunk.pinyin)
                                        .font(.caption).foregroundColor(.secondary)
                                        .frame(minWidth: 80, alignment: .leading)
                                    Text(chunk.meaning)
                                        .font(.caption).foregroundColor(.secondary)
                                    Spacer()
                                }
                                .padding(.horizontal, 10).padding(.vertical, 4)
                                .background(color.opacity(0.05))
                                .clipShape(RoundedRectangle(cornerRadius: 6))
                            }
                        }
                        .transition(.opacity.combined(with: .move(edge: .top)))
                    }
                }

                if let note = card.usageNote {
                    HStack(alignment: .top, spacing: 6) {
                        Image(systemName: "lightbulb.fill")
                            .font(.caption).foregroundColor(.yellow)
                        Text(note)
                            .font(.caption).foregroundColor(.secondary)
                    }
                    .padding(10)
                    .background(Color.yellow.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }
            .padding(16)
        }
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.07), radius: 10, x: 0, y: 4)
    }
}

// MARK: - Number context card view

struct NumberContextCardView: View {
    let card: NumberContextCard
    let color: Color
    @StateObject private var speech = ChineseSpeechSynthesizer()

    var body: some View {
        VStack(spacing: 0) {
            // Rule header
            ZStack {
                RoundedRectangle(cornerRadius: 16)
                    .fill(color.opacity(0.1))
                    .frame(height: 80)
                HStack {
                    Image(systemName: "number.circle.fill")
                        .font(.largeTitle).foregroundColor(color)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Rule")
                            .font(.caption).foregroundColor(.secondary)
                        Text(card.rule.rawValue)
                            .font(.subheadline).fontWeight(.bold).foregroundColor(color)
                    }
                    Spacer()
                }
                .padding(.horizontal, 20)
            }

            VStack(alignment: .leading, spacing: 14) {
                Text(card.explanation)
                    .font(.subheadline).foregroundColor(.primary)

                if !card.contrastPairs.isEmpty {
                    Text("Compare")
                        .font(.caption).fontWeight(.bold).foregroundColor(color)
                    ForEach(card.contrastPairs) { pair in
                        HStack(spacing: 10) {
                            // Correct
                            VStack(spacing: 4) {
                                Button { speech.speak(pair.correctUsage) } label: {
                                    Text(pair.correctUsage)
                                        .font(.headline).fontWeight(.semibold)
                                }
                                Text(pair.correctPinyin)
                                    .font(.caption2).foregroundColor(color)
                                Text(pair.correctNote)
                                    .font(.caption2).foregroundColor(.green)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(Color.green.opacity(0.08))
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                            // Wrong
                            VStack(spacing: 4) {
                                Text(pair.wrongUsage)
                                    .font(.headline).fontWeight(.semibold)
                                    .foregroundColor(.gray)
                                Text(pair.wrongNote)
                                    .font(.caption2).foregroundColor(.red)
                                    .multilineTextAlignment(.center)
                            }
                            .padding(10)
                            .frame(maxWidth: .infinity)
                            .background(Color.red.opacity(0.06))
                            .clipShape(RoundedRectangle(cornerRadius: 10))
                        }
                    }
                }

                if !card.examples.isEmpty {
                    Divider()
                    Text("Examples")
                        .font(.caption).fontWeight(.bold).foregroundColor(color)
                    ForEach(card.examples) { example in
                        HStack(alignment: .top, spacing: 10) {
                            Button { speech.speak(example.chinese) } label: {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text(example.chinese)
                                        .font(.subheadline).fontWeight(.medium)
                                    Text(example.pinyin)
                                        .font(.caption2).foregroundColor(color)
                                }
                            }
                            .frame(minWidth: 100, alignment: .leading)
                            VStack(alignment: .leading, spacing: 2) {
                                Text(example.english)
                                    .font(.caption).foregroundColor(.secondary)
                                if !example.context.isEmpty {
                                    Text(example.context)
                                        .font(.caption2).foregroundColor(.secondary).italic()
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
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .shadow(color: .black.opacity(0.07), radius: 10, x: 0, y: 4)
    }
}
