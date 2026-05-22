//
//  FlashcardView.swift
//  cangjie
//
//  HSK-filtered flashcard drill — front: hanzi, back: pinyin + meaning + examples.
//

import SwiftUI

// MARK: - Entry / level picker

struct FlashcardView: View {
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
                        Text(L.flashcardsTitle)
                            .font(Font.custom("Georgia", size: 34))
                            .foregroundColor(CJColors.inkDynamic)
                        Text(L.chooseLevelDrill)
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
                                LevelPickerRow(level: level, count: count, isSelected: selectedLevel == level) {
                                    selectedLevel = level
                                }
                            }

                            // All levels
                            let total = db.characters.count
                            LevelPickerRow(level: 0, count: total, isSelected: selectedLevel == 0) {
                                selectedLevel = 0
                            }
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 16)
                        .padding(.bottom, 40)
                    }

                    // Start button
                    Button {
                        isDrilling = true
                    } label: {
                        Text(L.startDrill)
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
                    Button(L.cancel) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .fullScreenCover(isPresented: $isDrilling) {
                if let level = selectedLevel {
                    let cards = level == 0
                        ? db.characters.shuffled()
                        : db.characters.filter { $0.hskLevel == level }.shuffled()
                    FlashcardDrillView(cards: cards, levelLabel: level == 0 ? "All HSK" : "HSK \(level)")
                }
            }
        }
        .navigationViewStyle(.stack)
    }
}

// MARK: - Level picker row

private struct LevelPickerRow: View {
    let level: Int
    let count: Int
    let isSelected: Bool
    let onTap: () -> Void

    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 14) {
                // Level badge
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
                    Text(level == 0 ? L.allLevels : "HSK \(level)")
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

// MARK: - Drill session

struct FlashcardDrillView: View {
    let cards: [ChineseCharacter]
    let levelLabel: String

    @Environment(\.dismiss) private var dismiss
    @StateObject private var speech = ChineseSpeechSynthesizer()
    @AppStorage("dailyCardsReviewed") private var dailyCardsReviewed: Int = 0
    @AppStorage("dailyGoalDate") private var dailyGoalDate: String = ""

    @State private var currentIndex = 0
    @State private var isFlipped = false
    @State private var dragOffset: CGFloat = 0
    @State private var isDone = false
    @State private var knownCount = 0

    private var current: ChineseCharacter? {
        cards.indices.contains(currentIndex) ? cards[currentIndex] : nil
    }

    var body: some View {
        ZStack {
            CJColors.paperDynamic.ignoresSafeArea()

            if isDone {
                doneView
            } else {
                VStack(spacing: 0) {
                    // Top bar
                    HStack {
                        Button(L.exit) { dismiss() }
                            .font(Font.custom("Georgia", size: 15))
                            .foregroundColor(CJColors.inkMidDynamic)

                        Spacer()

                        Text("\(currentIndex + 1) / \(cards.count)")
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
                                .frame(width: cards.isEmpty ? 0 : geo.size.width * CGFloat(currentIndex) / CGFloat(cards.count), height: 3)
                        }
                    }
                    .frame(height: 3)

                    Spacer()

                    if let char = current {
                        flashcard(char: char)
                    }

                    Spacer()

                    // Action buttons — only shown when flipped
                    if isFlipped {
                        actionButtons
                            .transition(.move(edge: .bottom).combined(with: .opacity))
                    } else {
                        Text(L.tapToReveal)
                            .font(Font.custom("Georgia", size: 13).italic())
                            .foregroundColor(CJColors.inkFaintDynamic)
                            .padding(.bottom, 32)
                    }
                }
            }
        }
    }

    // MARK: - Flashcard

    private func flashcard(char: ChineseCharacter) -> some View {
        ZStack {
            // Front (character)
            frontFace(char: char)
                .opacity(isFlipped ? 0 : 1)
                .rotation3DEffect(.degrees(isFlipped ? 90 : 0), axis: (x: 0, y: 1, z: 0))

            // Back (pinyin + meaning)
            backFace(char: char)
                .opacity(isFlipped ? 1 : 0)
                .rotation3DEffect(.degrees(isFlipped ? 0 : -90), axis: (x: 0, y: 1, z: 0))
        }
        .padding(.horizontal, 24)
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.3)) { isFlipped = true }
            if !isFlipped { speech.speak(char.character) }
        }
        .gesture(
            DragGesture()
                .onChanged { v in dragOffset = v.translation.width }
                .onEnded { v in
                    if isFlipped {
                        if v.translation.width > 80 { advance(known: true) }
                        else if v.translation.width < -80 { advance(known: false) }
                    }
                    dragOffset = 0
                }
        )
        .offset(x: dragOffset)
        .animation(.interactiveSpring(), value: dragOffset)
    }

    private func frontFace(char: ChineseCharacter) -> some View {
        VStack(spacing: 16) {
            ZStack {
                CrosshairGrid()
                Text(char.character)
                    .font(CJFont.hanLarge(140))
                    .foregroundColor(CJColors.inkDynamic)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 260)

            HSKBadge(level: char.hskLevel)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .cjCard(cornerRadius: 20)
    }

    private func backFace(char: ChineseCharacter) -> some View {
        VStack(spacing: 16) {
            // Character (smaller on back)
            Text(char.character)
                .font(CJFont.hanLarge(64))
                .foregroundColor(CJColors.inkDynamic)

            HairlineRule()

            // Pinyin + meaning
            VStack(spacing: 8) {
                PinyinText(text: char.pinyin, size: 28)
                Text(char.meaning)
                    .font(Font.custom("Georgia", size: 16).italic())
                    .foregroundColor(CJColors.inkSoftDynamic)
                    .multilineTextAlignment(.center)
            }

            // Traditional
            if let trad = char.traditional, trad != char.character {
                HStack(spacing: 6) {
                    Text("Trad.")
                        .font(.system(size: 10, weight: .semibold))
                        .kerning(0.5)
                        .foregroundColor(CJColors.inkMuteDynamic)
                    Text(trad)
                        .font(CJFont.hanSmall(20))
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }

            // Examples
            if !char.examples.isEmpty {
                HairlineRule()
                VStack(alignment: .leading, spacing: 6) {
                    ForEach(char.examples.prefix(2)) { ex in
                        VStack(alignment: .leading, spacing: 1) {
                            Text(ex.phrase)
                                .font(CJFont.hanSmall(15))
                                .foregroundColor(CJColors.inkDynamic)
                            Text(ex.meaning)
                                .font(Font.custom("Georgia", size: 11).italic())
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }

            // Speaker
            SpeakerButton(action: { speech.speak(char.character) }, size: 32)
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .cjCard(cornerRadius: 20)
    }

    // MARK: - Action buttons

    private var actionButtons: some View {
        HStack(spacing: 12) {
            Button {
                advance(known: false)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "xmark")
                        .font(.system(size: 14))
                    Text(L.again)
                        .font(Font.custom("Georgia", size: 15))
                }
                .foregroundColor(CJColors.vermillionDynamic)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(CJColors.vermBgDynamic)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(CJColors.vermillionDynamic.opacity(0.3), lineWidth: 0.5))
            }
            .buttonStyle(PlainButtonStyle())

            Button {
                advance(known: true)
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark")
                        .font(.system(size: 14))
                    Text(L.gotIt)
                        .font(Font.custom("Georgia", size: 15))
                }
                .foregroundColor(CJColors.mossDynamic)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(CJColors.mossBgDynamic)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(CJColors.mossDynamic.opacity(0.3), lineWidth: 0.5))
            }
            .buttonStyle(PlainButtonStyle())
        }
        .padding(.horizontal, 24)
        .padding(.bottom, 32)
    }

    // MARK: - Done view

    private var doneView: some View {
        VStack(spacing: 24) {
            Spacer()
            SealStamp(hanzi: "完", size: 72)
            VStack(spacing: 8) {
                Text(L.deckComplete)
                    .font(Font.custom("Georgia", size: 28))
                    .foregroundColor(CJColors.inkDynamic)
                Text("\(knownCount) \(L.of) \(cards.count) \(L.known)")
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

    // MARK: - Navigation

    private func recordCard() {
        let today = DateFormatter.localizedString(from: Date(), dateStyle: .short, timeStyle: .none)
        if dailyGoalDate != today {
            dailyCardsReviewed = 0
            dailyGoalDate = today
        }
        dailyCardsReviewed += 1
        // Cumulative total for achievements
        let total = UserDefaults.standard.integer(forKey: "totalCardsReviewed") + 1
        UserDefaults.standard.set(total, forKey: "totalCardsReviewed")
    }

    private func advance(known: Bool) {
        if known { knownCount += 1 }
        recordCard()
        withAnimation(.easeInOut(duration: 0.2)) {
            isFlipped = false
            if currentIndex + 1 < cards.count {
                currentIndex += 1
            } else {
                isDone = true
            }
        }
    }
}
