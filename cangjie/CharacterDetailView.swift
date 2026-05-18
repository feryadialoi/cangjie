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

    var body: some View {
        // No NavigationView — caller already provides one (sheet context)
        ScrollView {
            VStack(spacing: 20) {
                CharacterDisplaySection(character: character, speechSynthesizer: speechSynthesizer)
                StrokeOrderSection(character: character)
                CharacterInfoSection(character: character)
                ExamplesSection(examples: character.examples, speechSynthesizer: speechSynthesizer)
                PracticeButton(character: character)
            }
            .padding()
        }
        .background(Color(UIColor.systemGroupedBackground))
        .navigationTitle("Character Details")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button("Done") { dismiss() }
            }
        }
    }
}

// MARK: - Character display

struct CharacterDisplaySection: View {
    let character: ChineseCharacter
    let speechSynthesizer: ChineseSpeechSynthesizer

    var body: some View {
        VStack(spacing: 14) {
            // Large character
            VStack(spacing: 4) {
                Text(character.character)
                    .font(.system(size: 110, weight: .light, design: .serif))
                    .foregroundColor(.primary)
                if let trad = character.traditional {
                    Text("(\(trad))")
                        .font(.system(size: 34, weight: .light, design: .serif))
                        .foregroundColor(.secondary)
                }
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 20)
            .background(Color(UIColor.systemGray6))
            .clipShape(RoundedRectangle(cornerRadius: 16))

            // Pinyin + meaning
            VStack(spacing: 6) {
                Text(character.pinyin)
                    .font(.title2).fontWeight(.semibold)
                    .foregroundColor(.blue)
                Text(character.meaning)
                    .font(.title3).foregroundColor(.secondary)
            }

            // Speak button — plays Chinese pronunciation only
            SpeakButton(label: "Pronounce", color: .blue) {
                speechSynthesizer.speak(character.character)
            }

            // Difficulty badge
            Label(character.difficulty.rawValue, systemImage: "star.fill")
                .fontWeight(.semibold)
                .foregroundColor(character.difficulty.color)
                .padding(.horizontal, 14)
                .padding(.vertical, 5)
                .background(character.difficulty.color.opacity(0.15))
                .clipShape(Capsule())
        }
    }
}

private struct SpeakButton: View {
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Label(label, systemImage: "play.circle.fill")
                .font(.subheadline).fontWeight(.semibold)
                .foregroundColor(.white)
                .padding(.horizontal, 20)
                .padding(.vertical, 10)
                .background(color)
                .clipShape(Capsule())
        }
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

    // CTFont paths are in CoreText coords (Y up). Flip to UIKit (Y down).
    let bounds = cgPath.boundingBox
    var flip = CGAffineTransform(scaleX: 1, y: -1)
        .translatedBy(x: 0, y: -bounds.maxY - bounds.minY)
    // Center in canvas
    let cx = (canvasSize - bounds.width) / 2 - bounds.minX
    let cy = (canvasSize - bounds.height) / 2
    flip = flip.translatedBy(x: cx, y: -cy)

    let flipped = cgPath.copy(using: &flip) ?? cgPath

    // Split by subpaths — each move+close is one contour (stroke component)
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
            HStack {
                Text("Stroke Order")
                    .font(.headline).fontWeight(.semibold)
                Spacer()
                Button(showingStrokes ? "Hide" : "Show") {
                    withAnimation { showingStrokes.toggle() }
                    if !showingStrokes { reset() }
                }
                .font(.subheadline).foregroundColor(.blue)
            }

            if showingStrokes {
                VStack(spacing: 14) {
                    GeometryReader { geo in
                        let side = geo.size.width
                        ZStack {
                            // White background
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color(UIColor.systemBackground))

                            // Dashed crosshair guides
                            Canvas { ctx, size in
                                var p = Path()
                                p.move(to: CGPoint(x: size.width/2, y: 8))
                                p.addLine(to: CGPoint(x: size.width/2, y: size.height-8))
                                p.move(to: CGPoint(x: 8, y: size.height/2))
                                p.addLine(to: CGPoint(x: size.width-8, y: size.height/2))
                                ctx.stroke(p, with: .color(.gray.opacity(0.18)),
                                           style: StrokeStyle(lineWidth: 1, dash: [5,4]))
                            }

                            // All subpaths: previously revealed = dark, current = red, future = faint ghost
                            Canvas { ctx, _ in
                                for (i, path) in subpaths.enumerated() {
                                    if i < revealedCount - 1 {
                                        // Already drawn strokes
                                        ctx.fill(path, with: .color(.primary.opacity(0.85)))
                                    } else if i == revealedCount - 1 {
                                        // Current stroke — red highlight
                                        ctx.fill(path, with: .color(.red.opacity(0.9)))
                                    } else {
                                        // Upcoming strokes — ghost
                                        ctx.fill(path, with: .color(.blue.opacity(0.06)))
                                    }
                                }
                            }
                            .frame(width: side, height: side)

                            // Counter badge
                            VStack {
                                HStack {
                                    Spacer()
                                    Text("\(revealedCount) / \(subpaths.count)")
                                        .font(.caption2).fontWeight(.bold)
                                        .foregroundColor(.white)
                                        .padding(.horizontal, 8).padding(.vertical, 4)
                                        .background(Color.blue.opacity(0.7))
                                        .clipShape(Capsule())
                                        .padding(10)
                                }
                                Spacer()
                            }
                            .frame(width: side, height: side)
                        }
                        .frame(width: side, height: side)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.gray.opacity(0.2)))
                        .onAppear {
                            if canvasSize != side {
                                canvasSize = side
                                subpaths = glyphSubpaths(for: character.character, canvasSize: side)
                            }
                        }
                    }
                    .aspectRatio(1, contentMode: .fit)

                    // Stroke label
                    let strokeName = revealedCount > 0 && revealedCount <= character.strokes.count
                        ? character.strokes[revealedCount - 1].type.description
                        : ""
                    if !strokeName.isEmpty {
                        Text("Stroke \(revealedCount): \(strokeName)")
                            .font(.subheadline).foregroundColor(.secondary)
                    }

                    // Controls
                    HStack(spacing: 24) {
                        Button { reset() } label: {
                            Image(systemName: "arrow.counterclockwise.circle.fill")
                                .font(.title2).foregroundColor(.orange)
                        }
                        Button {
                            stopPlayback()
                            if revealedCount > 0 { revealedCount -= 1 }
                        } label: {
                            Image(systemName: "chevron.left.circle.fill")
                                .font(.title2)
                                .foregroundColor(revealedCount > 0 ? .blue : .gray)
                        }
                        .disabled(revealedCount == 0)

                        Button { isPlaying ? stopPlayback() : startPlayback() } label: {
                            Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                                .font(.title).foregroundColor(.blue)
                        }

                        Button {
                            stopPlayback()
                            if revealedCount < subpaths.count { revealedCount += 1 }
                        } label: {
                            Image(systemName: "chevron.right.circle.fill")
                                .font(.title2)
                                .foregroundColor(revealedCount < subpaths.count ? .blue : .gray)
                        }
                        .disabled(revealedCount >= subpaths.count)
                    }
                }
            }
        }
        .padding()
        .background(Color(UIColor.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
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

// MARK: - Info section

struct CharacterInfoSection: View {
    let character: ChineseCharacter

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Character Information")
                .font(.headline).fontWeight(.semibold)

            InfoRow(title: "HSK Level", value: "HSK \(character.hskLevel)")
            InfoRow(title: "Difficulty", value: character.difficulty.rawValue)
            InfoRow(title: "Strokes", value: "\(character.strokes.count)")
            if !character.radicals.isEmpty {
                InfoRow(title: "Radicals", value: character.radicals.joined(separator: "  "))
            }
            if let trad = character.traditional {
                InfoRow(title: "Traditional", value: trad)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}

struct InfoRow: View {
    let title: String
    let value: String

    var body: some View {
        HStack {
            Text(title).foregroundColor(.secondary).fontWeight(.medium)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
        .font(.subheadline)
    }
}

// MARK: - Examples with pinyin + meaning

struct ExamplesSection: View {
    let examples: [Example]
    let speechSynthesizer: ChineseSpeechSynthesizer

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Example Usage")
                .font(.headline).fontWeight(.semibold)

            VStack(spacing: 10) {
                ForEach(examples) { example in
                    ExampleRow(example: example, speechSynthesizer: speechSynthesizer)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(Color(UIColor.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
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
                VStack(alignment: .leading, spacing: 2) {
                    Text(example.phrase)
                        .font(.title3).fontWeight(.medium)
                        .foregroundColor(.primary)
                    if !pinyin.isEmpty {
                        Text(pinyin)
                            .font(.caption)
                            .foregroundColor(.blue)
                    }
                    Text(example.meaning)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
                Image(systemName: "speaker.wave.2")
                    .font(.caption)
                    .foregroundColor(.blue.opacity(0.5))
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

// MARK: - Practice button

struct PracticeButton: View {
    let character: ChineseCharacter
    @State private var isShowingPractice = false

    var body: some View {
        Button { isShowingPractice = true } label: {
            Label("Practice Writing", systemImage: "pencil.and.scribble")
                .font(.headline)
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding()
                .background(
                    LinearGradient(colors: [.blue, .purple], startPoint: .leading, endPoint: .trailing)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .sheet(isPresented: $isShowingPractice) {
            CharacterPracticeView(character: character)
        }
    }
}

#Preview {
    NavigationView {
        CharacterDetailView(
            character: ChineseCharacterDatabase.shared.characters.first ?? ChineseCharacter(
                id: UUID.characterID(for: "你"),
                character: "你", traditional: nil, pinyin: "nǐ", meaning: "you",
                strokes: [], radicals: [], examples: [Example(phrase: "你好", meaning: "hello"), Example(phrase: "你们", meaning: "you all")], difficulty: .beginner, hskLevel: 1
            ),
            speechSynthesizer: ChineseSpeechSynthesizer()
        )
    }
}
