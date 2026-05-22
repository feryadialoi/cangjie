//
//  CharacterDetailView.swift
//  cangjie
//

import SwiftUI

// MARK: - Root

struct CharacterDetailView: View {
    let character: ChineseCharacter
    let speechSynthesizer: ChineseSpeechSynthesizer
    @Environment(\.dismiss) private var dismiss
    @State private var isBookmarked = false

    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                CharacterHeroSection(character: character, speechSynthesizer: speechSynthesizer)
                CharacterFactStrip(character: character)
                StrokeOrderSection(character: character)
                ExamplesSection(examples: character.examples, speechSynthesizer: speechSynthesizer)
                EtymologySection(character: character)
                PracticeButton(character: character)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(CJColors.paperDynamic.ignoresSafeArea())
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
        .toolbarBackground(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button(L.done) { dismiss() }
                    .foregroundColor(CJColors.inkMidDynamic)
            }
        }
    }
}

// MARK: - Hero section

struct CharacterHeroSection: View {
    let character: ChineseCharacter
    let speechSynthesizer: ChineseSpeechSynthesizer
    @ObservedObject private var srs = SRSStore.shared

    var body: some View {
        VStack(spacing: 16) {
            // Large hanzi with crosshair grid
            let hasTrad = character.traditional != nil && character.traditional != character.character
            ZStack {
                CrosshairGrid()
                VStack(spacing: 8) {
                    Text(character.character)
                        .font(CJFont.hanLarge(hasTrad ? 120 : 160))
                        .foregroundColor(CJColors.inkDynamic)
                    if let trad = character.traditional, trad != character.character {
                        VStack(spacing: 2) {
                            Text(trad)
                                .font(CJFont.hanLarge(48))
                                .foregroundColor(CJColors.inkMuteDynamic)
                            Text(L.traditional)
                                .font(.system(size: 8, weight: .semibold))
                                .kerning(1.5)
                                .foregroundColor(CJColors.inkFaintDynamic)
                        }
                    }
                }
                .padding(.vertical, 24)
            }
            .frame(maxWidth: .infinity)
            .cjCard(cornerRadius: 16)

            // Pinyin
            PinyinText(text: character.pinyin, size: 30)

            // Meaning
            Text(character.meaning)
                .font(Font.custom("Georgia", size: 17).italic())
                .foregroundColor(CJColors.inkSoftDynamic)
                .multilineTextAlignment(.center)

            // Action buttons row
            HStack(spacing: 10) {
                // Hear pronunciation
                Button {
                    speechSynthesizer.speak(character.character)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "speaker.wave.2")
                            .font(.system(size: 14))
                        Text(L.pronounce)
                            .font(.system(size: 14, weight: .regular))
                    }
                    .foregroundColor(CJColors.inkDynamic)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.clear)
                    .clipShape(Capsule())
                    .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                }

                // Add / remove from SRS
                let isAdded = srs.isAdded(character.character)
                Button {
                    if isAdded {
                        srs.removeCard(for: character.character)
                    } else {
                        srs.addCard(for: character.character)
                    }
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: isAdded ? "checkmark" : "plus")
                            .font(.system(size: 14))
                        Text(isAdded ? L.inReview : L.addToReview)
                            .font(.system(size: 14, weight: .regular))
                    }
                    .foregroundColor(isAdded ? CJColors.mossDynamic : CJColors.vermillionDynamic)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.clear)
                    .clipShape(Capsule())
                    .overlay(Capsule().strokeBorder(
                        isAdded ? CJColors.mossDynamic.opacity(0.5) : CJColors.vermillionDynamic.opacity(0.5),
                        lineWidth: 0.5
                    ))
                }
            }
        }
        .padding(.top, 8)
    }
}

// MARK: - Quick facts strip

struct CharacterFactStrip: View {
    let character: ChineseCharacter

    private var radicalsDisplay: String {
        character.radicals.isEmpty ? "—" : character.radicals.joined(separator: " ")
    }

    var body: some View {
        HStack(spacing: 0) {
            FactCell(label: "HSK", value: "\(character.hskLevel)")
            factDivider
            FactCell(label: "STROKES", value: "\(character.strokes.count)")
            factDivider
            FactCell(label: L.radical, value: radicalsDisplay)
            if let trad = character.traditional, trad != character.character {
                factDivider
                FactCell(label: "TRAD.", value: trad)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .cjCard(cornerRadius: 12)
    }

    private var factDivider: some View {
        Rectangle()
            .fill(CJColors.ruleDynamic)
            .frame(width: 0.5)
            .padding(.vertical, 8)
    }
}

private struct FactCell: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 8, weight: .semibold))
                .kerning(1.2)
                .foregroundColor(CJColors.inkMuteDynamic)
            Text(value)
                .font(Font.custom("Georgia", size: 18))
                .foregroundColor(CJColors.inkDynamic)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Glyph path extractor

private func glyphSubpaths(for character: String, canvasSize: CGFloat) -> [Path] {
    guard let scalar = character.unicodeScalars.first else { return [] }

    let fontSize: CGFloat = canvasSize * 0.78
    let font = CTFontCreateWithName("PingFangSC-Light" as CFString, fontSize, nil)

    var glyph = CTFontGetGlyphWithName(font, scalar.description as CFString)
    if glyph == 0 {
        var unichars = [UniChar(scalar.value & 0xFFFF)]
        CTFontGetGlyphsForCharacters(font, &unichars, &glyph, 1)
    }

    guard glyph != 0,
          let cgPath = CTFontCreatePathForGlyph(font, glyph, nil) else { return [] }

    let bounds = cgPath.boundingBox
    var flip = CGAffineTransform(scaleX: 1, y: -1)
        .translatedBy(x: 0, y: -bounds.maxY - bounds.minY)
    let cx = (canvasSize - bounds.width) / 2 - bounds.minX
    let cy = (canvasSize - bounds.height) / 2
    flip = flip.translatedBy(x: cx, y: -cy)

    let flipped = cgPath.copy(using: &flip) ?? cgPath

    var subpaths: [Path] = []
    var current = Path()
    var hasContent = false

    flipped.applyWithBlock { element in
        switch element.pointee.type {
        case .moveToPoint:
            if hasContent { subpaths.append(current); current = Path() }
            current.move(to: element.pointee.points[0])
            hasContent = false
        case .addLineToPoint:
            current.addLine(to: element.pointee.points[0])
            hasContent = true
        case .addQuadCurveToPoint:
            current.addQuadCurve(to: element.pointee.points[1], control: element.pointee.points[0])
            hasContent = true
        case .addCurveToPoint:
            current.addCurve(to: element.pointee.points[2],
                             control1: element.pointee.points[0],
                             control2: element.pointee.points[1])
            hasContent = true
        case .closeSubpath:
            current.closeSubpath()
            if hasContent { subpaths.append(current); current = Path(); hasContent = false }
        @unknown default: break
        }
    }
    if hasContent { subpaths.append(current) }
    return subpaths
}

// MARK: - Corner ornaments (L-bracket corners for canvas card)

struct CornerOrnaments: View {
    var cornerRadius: CGFloat = 14

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let arm: CGFloat = 12
            let inset: CGFloat = cornerRadius == 0 ? 4 : cornerRadius * 0.55
            Canvas { ctx, _ in
                let corners: [(CGPoint, Bool, Bool)] = [
                    (CGPoint(x: inset, y: inset), false, false),
                    (CGPoint(x: w - inset, y: inset), true, false),
                    (CGPoint(x: w - inset, y: h - inset), true, true),
                    (CGPoint(x: inset, y: h - inset), false, true),
                ]
                for (origin, flipX, flipY) in corners {
                    var p = Path()
                    let xSign: CGFloat = flipX ? -1 : 1
                    let ySign: CGFloat = flipY ? -1 : 1
                    p.move(to: CGPoint(x: origin.x + xSign * arm, y: origin.y))
                    p.addLine(to: origin)
                    p.addLine(to: CGPoint(x: origin.x, y: origin.y + ySign * arm))
                    ctx.stroke(p, with: .color(CJColors.vermillionDynamic.opacity(0.7)),
                               style: StrokeStyle(lineWidth: 1, lineCap: .square))
                }
            }
        }
    }
}

// MARK: - Stroke order

struct StrokeOrderSection: View {
    let character: ChineseCharacter
    @State private var showingStrokes = false
    @State private var revealedCount: Int = 0
    @State private var isPlaying = false
    @State private var timer: Timer?
    @State private var subpaths: [Path] = []
    @State private var canvasSize: CGFloat = 0

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Section header
            HStack {
                CJSectionHeader(label: L.strokeOrder, marker: "Ⅰ")
                Spacer()
                Button(showingStrokes ? L.hide : L.show) {
                    withAnimation { showingStrokes.toggle() }
                    if !showingStrokes { reset() }
                }
                .font(Font.custom("Georgia", size: 13).italic())
                .foregroundColor(CJColors.vermillionDynamic)
            }

            if showingStrokes {
                VStack(spacing: 14) {
                    GeometryReader { geo in
                        let side = geo.size.width
                        ZStack {
                            // Card background — sharp corners to match L-bracket ornaments
                            Rectangle()
                                .fill(CJColors.paperCardDynamic)

                            // Dashed crosshair guides
                            Canvas { ctx, size in
                                var p = Path()
                                p.move(to: CGPoint(x: size.width/2, y: 8))
                                p.addLine(to: CGPoint(x: size.width/2, y: size.height-8))
                                p.move(to: CGPoint(x: 8, y: size.height/2))
                                p.addLine(to: CGPoint(x: size.width-8, y: size.height/2))
                                ctx.stroke(p, with: .color(CJColors.ruleDynamic.opacity(0.7)),
                                           style: StrokeStyle(lineWidth: 0.5, dash: [5, 4]))
                            }

                            // Stroke rendering
                            Canvas { ctx, _ in
                                let allRevealed = revealedCount >= subpaths.count
                                for (i, path) in subpaths.enumerated() {
                                    if allRevealed || i < revealedCount - 1 {
                                        ctx.fill(path, with: .color(CJColors.inkDynamic.opacity(0.85)))
                                    } else if i == revealedCount - 1 {
                                        ctx.fill(path, with: .color(CJColors.vermillionDynamic.opacity(0.9)))
                                    } else {
                                        ctx.fill(path, with: .color(CJColors.ruleDynamic.opacity(0.3)))
                                    }
                                }
                            }
                            .frame(width: side, height: side)

                            // Counter badge
                            VStack {
                                HStack {
                                    Spacer()
                                    Text("\(revealedCount) / \(subpaths.count)")
                                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                                        .foregroundColor(CJColors.inkSoftDynamic)
                                        .padding(.horizontal, 9).padding(.vertical, 4)
                                        .background(CJColors.paperDeepDynamic)
                                        .clipShape(Capsule())
                                        .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                                        .padding(12)
                                }
                                Spacer()
                            }
                            .frame(width: side, height: side)
                        }
                        .frame(width: side, height: side)
                        .overlay(Rectangle()
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                        .overlay(CornerOrnaments(cornerRadius: 0))
                        .onAppear {
                            if canvasSize != side {
                                canvasSize = side
                                if !character.strokes.isEmpty {
                                    let sorted = character.strokes.sorted { $0.order < $1.order }
                                    subpaths = SVGPathParser.paths(from: sorted.map(\.path), canvasSize: side)
                                } else {
                                    subpaths = glyphSubpaths(for: character.character, canvasSize: side)
                                }
                            }
                        }
                    }
                    .aspectRatio(1, contentMode: .fit)

                    // Stroke label
                    if revealedCount > 0 {
                        Text("Stroke \(revealedCount) of \(subpaths.count)")
                            .font(Font.custom("Georgia", size: 13).italic())
                            .foregroundColor(CJColors.inkMidDynamic)
                    }

                    // Playback controls
                    HStack(spacing: 20) {
                        // Reset — ghost 36×36
                        Button { reset() } label: {
                            Image(systemName: "arrow.counterclockwise")
                                .font(.system(size: 15, weight: .light))
                                .foregroundColor(CJColors.inkMidDynamic)
                                .frame(width: 36, height: 36)
                                .background(Color.clear)
                                .clipShape(Circle())
                                .overlay(Circle().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                        }

                        // Prev — ghost 36×36
                        Button {
                            stopPlayback()
                            if revealedCount > 0 { revealedCount -= 1 }
                        } label: {
                            Image(systemName: "chevron.left")
                                .font(.system(size: 15, weight: .light))
                                .foregroundColor(revealedCount > 0 ? CJColors.inkMidDynamic : CJColors.inkFaintDynamic)
                                .frame(width: 36, height: 36)
                                .background(Color.clear)
                                .clipShape(Circle())
                                .overlay(Circle().strokeBorder(
                                    revealedCount > 0 ? CJColors.ruleDynamic : CJColors.ruleDynamic.opacity(0.4),
                                    lineWidth: 0.5))
                        }
                        .disabled(revealedCount == 0)

                        // Play/Pause — filled 44×44
                        Button { isPlaying ? stopPlayback() : startPlayback() } label: {
                            ZStack {
                                Circle()
                                    .fill(CJColors.inkDynamic)
                                Image(systemName: isPlaying ? "pause" : "play.fill")
                                    .font(.system(size: 16, weight: .medium))
                                    .foregroundColor(CJColors.paperDynamic)
                                    .offset(x: isPlaying ? 0 : 1)
                            }
                            .frame(width: 44, height: 44)
                        }

                        // Next — ghost 36×36
                        Button {
                            stopPlayback()
                            if revealedCount < subpaths.count { revealedCount += 1 }
                        } label: {
                            Image(systemName: "chevron.right")
                                .font(.system(size: 15, weight: .light))
                                .foregroundColor(revealedCount < subpaths.count ? CJColors.inkMidDynamic : CJColors.inkFaintDynamic)
                                .frame(width: 36, height: 36)
                                .background(Color.clear)
                                .clipShape(Circle())
                                .overlay(Circle().strokeBorder(
                                    revealedCount < subpaths.count ? CJColors.ruleDynamic : CJColors.ruleDynamic.opacity(0.4),
                                    lineWidth: 0.5))
                        }
                        .disabled(revealedCount >= subpaths.count)
                    }
                }
            }
        }
        .padding(16)
        .cjCard(cornerRadius: 14)
        .onDisappear { stopPlayback() }
    }

    private func reset() {
        stopPlayback()
        revealedCount = 0
    }

    private func startPlayback() {
        if revealedCount >= subpaths.count { revealedCount = 0 }
        isPlaying = true
        timer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { _ in
            if revealedCount < subpaths.count {
                withAnimation(.easeInOut(duration: 0.25)) { revealedCount += 1 }
            } else {
                stopPlayback()
            }
        }
    }

    private func stopPlayback() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
    }
}

// MARK: - Examples section

struct ExamplesSection: View {
    let examples: [Example]
    let speechSynthesizer: ChineseSpeechSynthesizer

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            CJSectionHeader(label: L.inCompound, marker: "Ⅱ")
                .padding(.bottom, 2)

            VStack(spacing: 0) {
                ForEach(Array(examples.enumerated()), id: \.element.id) { index, example in
                    ExampleRow(example: example, speechSynthesizer: speechSynthesizer)
                    if index < examples.count - 1 {
                        HairlineRule()
                            .padding(.leading, 16)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .cjCard(cornerRadius: 14)
    }
}

private struct ExampleRow: View {
    let example: Example
    let speechSynthesizer: ChineseSpeechSynthesizer
    private let database = ChineseCharacterDatabase.shared

    private var pinyin: String {
        example.phrase.unicodeScalars.compactMap { scalar in
            database.findCharacter(String(scalar))?.pinyin
        }.joined(separator: " ")
    }

    var body: some View {
        Button {
            speechSynthesizer.speak(example.phrase)
        } label: {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(example.phrase)
                        .font(CJFont.hanSmall(20))
                        .foregroundColor(CJColors.inkDynamic)
                    if !pinyin.isEmpty {
                        PinyinText(text: pinyin, size: 12)
                    }
                    Text(example.meaning)
                        .font(Font.custom("Georgia", size: 12).italic())
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                Spacer()
                SpeakerButton(action: { speechSynthesizer.speak(example.phrase) }, size: 30)
            }
            .padding(.horizontal, 4)
            .padding(.vertical, 10)
            .contentShape(Rectangle())
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Etymology section

struct EtymologySection: View {
    let character: ChineseCharacter

    var body: some View {
        if !character.etymologyHint.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                CJSectionHeader(label: L.etymology, marker: "Ⅲ")
                    .padding(.bottom, 2)

                // Type badge
                Text(character.etymologyType.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .kerning(1.2)
                    .foregroundColor(CJColors.indigoDynamic)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(CJColors.indigoBgDynamic)
                    .clipShape(Capsule())

                // Hint body
                Text(character.etymologyHint)
                    .font(Font.custom("Georgia", size: 15).italic())
                    .foregroundColor(CJColors.inkSoftDynamic)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(16)
            .cjCard(cornerRadius: 14)
        }
    }
}

// MARK: - Practice button

struct PracticeButton: View {
    let character: ChineseCharacter
    @State private var isShowingPractice = false

    var body: some View {
        Button { isShowingPractice = true } label: {
            HStack(spacing: 14) {
                // Vermillion square icon
                ZStack {
                    RoundedRectangle(cornerRadius: 10)
                        .fill(CJColors.vermillionDynamic)
                    Image(systemName: "pencil")
                        .font(.system(size: 18, weight: .light))
                        .foregroundColor(.white)
                }
                .frame(width: 44, height: 44)

                // Title + subtitle
                VStack(alignment: .leading, spacing: 2) {
                    Text(L.practiceWriting)
                        .font(Font.custom("Georgia", size: 16))
                        .foregroundColor(CJColors.inkDynamic)
                    Text(L.practiceWritingSub)
                        .font(.system(size: 13))
                        .foregroundColor(CJColors.inkMuteDynamic)
                }

                Spacer()

                // Chevron
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .light))
                    .foregroundColor(CJColors.inkFaintDynamic)
            }
            .padding(14)
            .cjCard(cornerRadius: 14)
        }
        .buttonStyle(PlainButtonStyle())
        .sheet(isPresented: $isShowingPractice) {
            CharacterPracticeView(character: character)
                .presentationBackground(CJColors.paperDynamic)
        }
    }
}

#Preview {
    NavigationView {
        CharacterDetailView(
            character: ChineseCharacterDatabase.shared.characters.first ?? ChineseCharacter(
                id: UUID.characterID(for: "你"),
                character: "你", traditional: nil, pinyin: "nǐ", meaning: "you",
                strokes: [], radicals: [], examples: [Example(phrase: "你好", meaning: "hello"), Example(phrase: "你们", meaning: "you all")], difficulty: .beginner, hskLevel: 1, etymologyType: "", etymologyHint: ""
            ),
            speechSynthesizer: ChineseSpeechSynthesizer()
        )
    }
}
