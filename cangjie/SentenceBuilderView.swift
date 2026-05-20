//
//  SentenceBuilderView.swift
//  cangjie
//
//  Arrange shuffled word tiles to build the correct Chinese sentence.
//

import SwiftUI
import SQLite3

// MARK: - Sentence model

private struct SentenceQuestion: Identifiable {
    let id: String
    let chinese: String
    let english: String
    let tokens: [String]      // correct order
    var shuffled: [String]    // tiles to arrange
}

// MARK: - Load sentences from DB

private func loadSentences(count: Int = 20) -> [SentenceQuestion] {
    // Use SQLite3 directly (same as widget — no GRDB dependency needed here)
    guard let url = Bundle.main.url(forResource: "cangjie", withExtension: "sqlite") else { return [] }
    var db: OpaquePointer?
    guard sqlite3_open_v2(url.path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else { return [] }
    defer { sqlite3_close(db) }

    var stmt: OpaquePointer?
    let sql = """
        SELECT id, chinese, english FROM sentences
        WHERE length(chinese) BETWEEN 4 AND 12
        ORDER BY RANDOM()
        LIMIT ?
    """
    guard sqlite3_prepare_v2(db, sql, -1, &stmt, nil) == SQLITE_OK else { return [] }
    defer { sqlite3_finalize(stmt) }
    sqlite3_bind_int(stmt, 1, Int32(count))

    var results: [SentenceQuestion] = []
    while sqlite3_step(stmt) == SQLITE_ROW {
        func col(_ i: Int32) -> String { String(cString: sqlite3_column_text(stmt, i)) }
        let id = col(0)
        let chinese = col(1)
        let english = col(2)
        let tokens = tokenise(chinese)
        guard tokens.count >= 2 else { continue }
        results.append(SentenceQuestion(
            id: id, chinese: chinese, english: english,
            tokens: tokens, shuffled: tokens.shuffled()
        ))
    }
    return results
}

private func tokenise(_ sentence: String) -> [String] {
    // Split on every CJK character individually + keep multi-char words
    // Simple approach: each character is a tile (works well for Chinese)
    sentence
        .unicodeScalars
        .filter { scalar in
            let v = scalar.value
            return (0x4E00...0x9FFF).contains(v) ||   // CJK unified
                   (0x3400...0x4DBF).contains(v) ||   // CJK extension A
                   (0xFF00...0xFFEF).contains(v)       // fullwidth
        }
        .map { String($0) }
}

// MARK: - Entry view

struct SentenceBuilderView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var questions: [SentenceQuestion] = []
    @State private var currentIndex = 0
    @State private var isLoading = true
    @State private var isDone = false
    @State private var correctCount = 0

    private var current: SentenceQuestion? {
        questions.indices.contains(currentIndex) ? questions[currentIndex] : nil
    }

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()

                if isLoading {
                    ProgressView().tint(CJColors.vermillionDynamic)
                } else if isDone {
                    doneView
                } else if let q = current {
                    questionView(q)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Exit") { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !isDone && !isLoading {
                        Text("\(currentIndex + 1) / \(questions.count)")
                            .font(.system(size: 12, design: .monospaced))
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear {
            DispatchQueue.global(qos: .userInitiated).async {
                let loaded = loadSentences()
                DispatchQueue.main.async {
                    questions = loaded
                    isLoading = false
                }
            }
        }
    }

    // MARK: - Question view

    private func questionView(_ q: SentenceQuestion) -> some View {
        SentenceQuestionView(
            question: q,
            onCorrect: {
                correctCount += 1
                advance()
            },
            onSkip: { advance() }
        )
        .id(currentIndex)
    }

    private func advance() {
        withAnimation(.easeInOut(duration: 0.2)) {
            if currentIndex + 1 < questions.count {
                currentIndex += 1
            } else {
                isDone = true
            }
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
                .padding(.horizontal, 32).padding(.vertical, 12)
                .background(CJColors.vermillionDynamic)
                .clipShape(Capsule())
            Spacer()
        }
    }
}

// MARK: - Tile model with stable ID

private struct Tile: Identifiable {
    let id = UUID()
    let character: String
}

// MARK: - Single question view

private struct SentenceQuestionView: View {
    let question: SentenceQuestion
    let onCorrect: () -> Void
    let onSkip: () -> Void

    @State private var arranged: [Tile] = []
    @State private var remaining: [Tile] = []
    @State private var isCorrect: Bool? = nil
    @State private var showPinyin = false
    @StateObject private var speech = ChineseSpeechSynthesizer()
    private let db = ChineseCharacterDatabase.shared

    private var isComplete: Bool { remaining.isEmpty }
    private var builtSentence: String { arranged.map(\.character).joined() }

    private func pinyin(for char: String) -> String {
        db.findCharacter(char)?.pinyin ?? ""
    }

    var body: some View {
        VStack(spacing: 0) {
            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Rectangle().fill(CJColors.paperDeepDynamic).frame(height: 3)
                }
            }
            .frame(height: 3)

            ScrollView {
                VStack(spacing: 28) {
                    // English prompt
                    VStack(spacing: 8) {
                        Text("Build this sentence")
                            .font(.system(size: 10, weight: .semibold))
                            .kerning(1.5)
                            .foregroundColor(CJColors.inkMuteDynamic)
                        Text(question.english)
                            .font(Font.custom("Georgia", size: 18).italic())
                            .foregroundColor(CJColors.inkSoftDynamic)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.top, 24)
                    .padding(.horizontal, 20)

                    // Answer zone
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Your answer")
                            .font(.system(size: 9, weight: .semibold))
                            .kerning(1.2)
                            .foregroundColor(CJColors.inkMuteDynamic)
                            .padding(.horizontal, 4)

                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 12)
                                .fill(answerBg)
                                .overlay(RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(answerBorder, lineWidth: 0.5))
                                .frame(minHeight: 64)

                            if arranged.isEmpty {
                                Text("Tap tiles below to build the sentence")
                                    .font(Font.custom("Georgia", size: 14).italic())
                                    .foregroundColor(CJColors.inkFaintDynamic)
                                    .padding(.horizontal, 16)
                            } else {
                                FlowLayout(spacing: 6) {
                                    ForEach(arranged) { tile in
                                        Button {
                                            guard isCorrect == nil else { return }
                                            withAnimation(.spring(response: 0.25)) {
                                                arranged.removeAll { $0.id == tile.id }
                                                remaining.append(tile)
                                            }
                                        } label: {
                                            VStack(spacing: 2) {
                                                Text(tile.character)
                                                    .font(CJFont.hanSmall(22))
                                                    .foregroundColor(CJColors.inkDynamic)
                                                if showPinyin {
                                                    Text(pinyin(for: tile.character))
                                                        .font(.system(size: 9))
                                                        .foregroundColor(CJColors.vermillionDynamic)
                                                        .lineLimit(1)
                                                }
                                            }
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, showPinyin ? 6 : 8)
                                            .background(CJColors.paperDynamic)
                                            .clipShape(RoundedRectangle(cornerRadius: 8))
                                            .overlay(RoundedRectangle(cornerRadius: 8)
                                                .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                                .padding(12)
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    // Feedback
                    if let correct = isCorrect {
                        HStack(spacing: 8) {
                            Image(systemName: correct ? "checkmark.circle.fill" : "xmark.circle.fill")
                                .foregroundColor(correct ? CJColors.mossDynamic : CJColors.vermillionDynamic)
                            if correct {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Correct!")
                                        .font(Font.custom("Georgia", size: 15))
                                        .foregroundColor(CJColors.mossDynamic)
                                    if showPinyin {
                                        Text(question.tokens.map { pinyin(for: $0) }.filter { !$0.isEmpty }.joined(separator: " "))
                                            .font(.system(size: 11))
                                            .foregroundColor(CJColors.vermillionDynamic)
                                    }
                                }
                            } else {
                                VStack(alignment: .leading, spacing: 4) {
                                    Text("Correct answer:")
                                        .font(.system(size: 11))
                                        .foregroundColor(CJColors.inkMuteDynamic)
                                    Text(question.tokens.joined())
                                        .font(CJFont.hanSmall(18))
                                        .foregroundColor(CJColors.inkDynamic)
                                    if showPinyin {
                                        Text(question.tokens.map { pinyin(for: $0) }.filter { !$0.isEmpty }.joined(separator: " "))
                                            .font(.system(size: 11))
                                            .foregroundColor(CJColors.vermillionDynamic)
                                    }
                                }
                            }
                            Spacer()
                            SpeakerButton(action: { speech.speak(question.chinese) }, size: 30)
                        }
                        .padding(14)
                        .cjCard(cornerRadius: 12)
                        .padding(.horizontal, 20)
                    }

                    // Tile bank
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Available tiles")
                                .font(.system(size: 9, weight: .semibold))
                                .kerning(1.2)
                                .foregroundColor(CJColors.inkMuteDynamic)
                            Spacer()
                            Button {
                                withAnimation(.easeInOut(duration: 0.15)) { showPinyin.toggle() }
                            } label: {
                                HStack(spacing: 4) {
                                    Image(systemName: showPinyin ? "character.phonetic" : "character")
                                        .font(.system(size: 11))
                                    Text(showPinyin ? "Hide pinyin" : "Show pinyin")
                                        .font(.system(size: 11))
                                }
                                .foregroundColor(showPinyin ? CJColors.vermillionDynamic : CJColors.inkMuteDynamic)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                        .padding(.horizontal, 4)

                        FlowLayout(spacing: 8) {
                            ForEach(remaining) { tile in
                                Button {
                                    guard isCorrect == nil else { return }
                                    withAnimation(.spring(response: 0.25)) {
                                        remaining.removeAll { $0.id == tile.id }
                                        arranged.append(tile)
                                    }
                                } label: {
                                    VStack(spacing: 2) {
                                        Text(tile.character)
                                            .font(CJFont.hanSmall(22))
                                            .foregroundColor(CJColors.inkDynamic)
                                        if showPinyin {
                                            Text(pinyin(for: tile.character))
                                                .font(.system(size: 9))
                                                .foregroundColor(CJColors.vermillionDynamic)
                                                .lineLimit(1)
                                        }
                                    }
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, showPinyin ? 6 : 10)
                                    .background(CJColors.paperCardDynamic)
                                    .clipShape(RoundedRectangle(cornerRadius: 8))
                                    .overlay(RoundedRectangle(cornerRadius: 8)
                                        .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                                }
                                .buttonStyle(PlainButtonStyle())
                            }
                        }
                    }
                    .padding(.horizontal, 20)

                    // Action buttons
                    HStack(spacing: 12) {
                        if isCorrect == nil {
                            Button("Skip") { onSkip() }
                                .font(Font.custom("Georgia", size: 14))
                                .foregroundColor(CJColors.inkMidDynamic)
                                .padding(.horizontal, 20).padding(.vertical, 10)
                                .background(Color.clear)
                                .clipShape(Capsule())
                                .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))

                            Button("Check") { checkAnswer() }
                                .font(Font.custom("Georgia", size: 14))
                                .foregroundColor(arranged.isEmpty ? CJColors.inkFaintDynamic : CJColors.paperDynamic)
                                .padding(.horizontal, 20).padding(.vertical, 10)
                                .background(arranged.isEmpty ? CJColors.paperEdgeDynamic : CJColors.vermillionDynamic)
                                .clipShape(Capsule())
                                .disabled(arranged.isEmpty)
                        } else {
                            Button("Next →") {
                                if isCorrect == true { onCorrect() } else { onSkip() }
                            }
                            .font(Font.custom("Georgia", size: 14))
                            .foregroundColor(CJColors.paperDynamic)
                            .padding(.horizontal, 24).padding(.vertical, 10)
                            .background(CJColors.vermillionDynamic)
                            .clipShape(Capsule())
                        }
                    }
                    .padding(.bottom, 40)
                }
            }
        }
        .onAppear {
            arranged = []
            remaining = question.shuffled.map { Tile(character: $0) }
        }
    }

    private var answerBg: Color {
        guard let correct = isCorrect else { return CJColors.paperDeepDynamic }
        return correct ? CJColors.mossBgDynamic : CJColors.vermBgDynamic
    }

    private var answerBorder: Color {
        guard let correct = isCorrect else { return CJColors.ruleDynamic }
        return correct ? CJColors.mossDynamic : CJColors.vermillionDynamic
    }

    private func checkAnswer() {
        let result = arranged.map(\.character).joined() == question.tokens.joined()
        withAnimation(.easeInOut(duration: 0.2)) { isCorrect = result }
        if result { speech.speak(question.chinese) }
    }
}

// MARK: - Flow layout (wrapping HStack)

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        let height = rows.map { $0.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0 }
            .reduce(0) { $0 + $1 + spacing } - spacing
        return CGSize(width: proposal.width ?? 0, height: max(height, 0))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: ProposedViewSize(bounds.size), subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            let rowHeight = row.map { $0.sizeThatFits(.unspecified).height }.max() ?? 0
            for view in row {
                let size = view.sizeThatFits(.unspecified)
                view.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += rowHeight + spacing
        }
    }

    private func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [[LayoutSubview]] {
        let maxWidth = proposal.width ?? .infinity
        var rows: [[LayoutSubview]] = [[]]
        var rowWidth: CGFloat = 0

        for view in subviews {
            let size = view.sizeThatFits(.unspecified)
            if rowWidth + size.width > maxWidth && !rows.last!.isEmpty {
                rows.append([])
                rowWidth = 0
            }
            rows[rows.count - 1].append(view)
            rowWidth += size.width + spacing
        }
        return rows
    }
}
