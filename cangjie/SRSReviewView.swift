//
//  SRSReviewView.swift
//  cangjie
//

import SwiftUI

struct SRSReviewView: View {
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var srs = SRSStore.shared
    @ObservedObject private var db = ChineseCharacterDatabase.shared
    @StateObject private var speech = ChineseSpeechSynthesizer()

    @State private var queue: [SRSCard] = []
    @State private var currentIndex = 0
    @State private var isRevealed = false
    @State private var sessionCorrect = 0
    @State private var sessionTotal = 0
    @State private var isDone = false

    private var current: SRSCard? { queue.indices.contains(currentIndex) ? queue[currentIndex] : nil }
    private var character: ChineseCharacter? {
        guard let c = current else { return nil }
        return db.findCharacter(c.id)
    }

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()

                if isDone {
                    doneView
                } else if let char = character {
                    reviewCard(char: char)
                } else {
                    doneView
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.exit) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !isDone {
                        Text("\(currentIndex + 1) / \(queue.count)")
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear { queue = srs.dueCards }
    }

    // MARK: - Review card

    private func reviewCard(char: ChineseCharacter) -> some View {
        VStack(spacing: 0) {
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(CJColors.paperDeepDynamic).frame(height: 3)
                    Rectangle()
                        .fill(CJColors.vermillionDynamic)
                        .frame(width: queue.isEmpty ? 0 : geo.size.width * CGFloat(currentIndex) / CGFloat(queue.count), height: 3)
                }
            }
            .frame(height: 3)

            ScrollView {
                VStack(spacing: 24) {
                    // Character hero
                    VStack(spacing: 12) {
                        ZStack {
                            CrosshairGrid()
                            Text(char.character)
                                .font(CJFont.hanLarge(120))
                                .foregroundColor(CJColors.inkDynamic)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 200)
                        .cjCard(cornerRadius: 16)

                        // Tap to reveal
                        if !isRevealed {
                            Button {
                                withAnimation(.easeInOut(duration: 0.2)) { isRevealed = true }
                                speech.speak(char.character)
                            } label: {
                                Text(L.tapToReveal)
                                    .font(Font.custom("Georgia", size: 15).italic())
                                    .foregroundColor(CJColors.inkMuteDynamic)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .cjCard(cornerRadius: 12)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.top, 20)

                    // Revealed info
                    if isRevealed {
                        VStack(spacing: 16) {
                            VStack(spacing: 6) {
                                PinyinText(text: char.pinyin, size: 26)
                                Text(char.meaning)
                                    .font(Font.custom("Georgia", size: 16).italic())
                                    .foregroundColor(CJColors.inkSoftDynamic)
                                    .multilineTextAlignment(.center)
                            }

                            if let trad = char.traditional, trad != char.character {
                                HStack(spacing: 6) {
                                    Text("Traditional:")
                                        .font(.system(size: 11))
                                        .foregroundColor(CJColors.inkMuteDynamic)
                                    Text(trad)
                                        .font(CJFont.hanSmall(18))
                                        .foregroundColor(CJColors.inkMidDynamic)
                                }
                            }

                            if !char.examples.isEmpty {
                                HairlineRule()
                                VStack(alignment: .leading, spacing: 8) {
                                    ForEach(char.examples.prefix(2)) { ex in
                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(ex.phrase)
                                                .font(CJFont.hanSmall(16))
                                                .foregroundColor(CJColors.inkDynamic)
                                            Text(ex.meaning)
                                                .font(Font.custom("Georgia", size: 12).italic())
                                                .foregroundColor(CJColors.inkMuteDynamic)
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding(14)
                                .cjCard(cornerRadius: 12)
                            }

                            // Rating buttons
                            ratingButtons
                        }
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                    }
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
    }

    // MARK: - Rating buttons

    private var ratingButtons: some View {
        VStack(spacing: 10) {
            CJSectionHeader(label: L.howWellRecall, marker: "§")

            HStack(spacing: 8) {
                RatingButton(label: L.again, sublabel: "< 1d", color: Color(hex: "#B83A2A")) {
                    rate(.again)
                }
                RatingButton(label: L.hard, sublabel: "~\(nextInterval(.hard))d", color: Color(hex: "#8B6914")) {
                    rate(.hard)
                }
                RatingButton(label: L.good, sublabel: "~\(nextInterval(.good))d", color: CJColors.mossDynamic) {
                    rate(.good)
                }
                RatingButton(label: L.easy, sublabel: "~\(nextInterval(.easy))d", color: CJColors.indigoDynamic) {
                    rate(.easy)
                }
            }
        }
        .padding(.top, 8)
    }

    // MARK: - Done view

    private var doneView: some View {
        VStack(spacing: 24) {
            Spacer()

            SealStamp(hanzi: "完", size: 72)

            VStack(spacing: 8) {
                Text(L.sessionComplete)
                    .font(Font.custom("Georgia", size: 28))
                    .foregroundColor(CJColors.inkDynamic)
                Text("\(sessionCorrect) \(L.of) \(sessionTotal) \(L.recalled)")
                    .font(Font.custom("Georgia", size: 15).italic())
                    .foregroundColor(CJColors.inkMuteDynamic)
            }

            Button(L.done) { dismiss() }
                .font(Font.custom("Georgia", size: 15))
                .foregroundColor(CJColors.paperDynamic)
                .padding(.horizontal, 32)
                .padding(.vertical, 12)
                .background(CJColors.vermillionDynamic)
                .clipShape(Capsule())

            Spacer()
        }
    }

    // MARK: - Actions

    private func rate(_ rating: SRSRating) {
        guard let card = current else { return }
        srs.review(card.id, rating: rating)
        sessionTotal += 1
        if rating.rawValue >= 2 { sessionCorrect += 1 }
        let total = UserDefaults.standard.integer(forKey: "totalCardsReviewed") + 1
        UserDefaults.standard.set(total, forKey: "totalCardsReviewed")

        withAnimation {
            isRevealed = false
            if currentIndex + 1 < queue.count {
                currentIndex += 1
            } else {
                isDone = true
            }
        }
    }

    private func nextInterval(_ rating: SRSRating) -> Int {
        guard let card = current else { return 1 }
        let q = rating.rawValue
        if q < 1 { return 1 }
        switch card.repetitions {
        case 0: return 1
        case 1: return 6
        default: return Int((Double(card.interval) * card.easeFactor).rounded())
        }
    }
}

// MARK: - Rating button

private struct RatingButton: View {
    let label: String
    let sublabel: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 3) {
                Text(label)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundColor(color)
                Text(sublabel)
                    .font(.system(size: 10))
                    .foregroundColor(color.opacity(0.7))
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(color.opacity(0.08))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(color.opacity(0.3), lineWidth: 0.5))
        }
        .buttonStyle(PlainButtonStyle())
    }
}
