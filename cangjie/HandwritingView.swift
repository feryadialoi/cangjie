//
//  HandwritingView.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import SwiftUI
import PencilKit

struct HandwritingView: View {
    @StateObject private var handwritingRecognizer = HandwritingRecognitionService()
    @State private var canvasView = PKCanvasView()
    @State private var recognizedText = ""
    @State private var recognizedCharacters: [ChineseCharacter] = []
    @State private var isRecognizing = false
    @State private var selectedCharacter: ChineseCharacter?
    @State private var showingCharacterDetail = false

    var body: some View {
        ZStack {
            CJColors.paperDynamic.ignoresSafeArea()

            VStack(spacing: 0) {
                // Page title
                VStack(alignment: .leading, spacing: 4) {
                    Text("Write")
                        .font(Font.custom("Georgia", size: 38))
                        .foregroundColor(CJColors.inkDynamic)
                    Text("Draw a character to recognize it")
                        .font(Font.custom("Georgia", size: 13).italic())
                        .foregroundColor(CJColors.inkMuteDynamic)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)

                VStack(spacing: 16) {
                    // Canvas area
                    ZStack {
                        RoundedRectangle(cornerRadius: 12)
                            .fill(CJColors.paperDeepDynamic)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                            )

                        // Rice grid overlay
                        RiceGridOverlay()
                            .clipShape(RoundedRectangle(cornerRadius: 12))

                        CanvasView(canvasView: $canvasView, onDrawingChanged: analyzeDrawing)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 300)
                    .padding(.horizontal, 16)

                    // Recognition results
                    if isRecognizing {
                        HStack(spacing: 8) {
                            ProgressView()
                                .tint(CJColors.inkMidDynamic)
                            Text("Recognizing…")
                                .font(Font.custom("Georgia", size: 13).italic())
                                .foregroundColor(CJColors.inkMidDynamic)
                        }
                        .padding(.vertical, 8)
                    } else if !recognizedCharacters.isEmpty {
                        RecognitionResultsView(
                            characters: recognizedCharacters,
                            onCharacterSelected: { character in
                                selectedCharacter = character
                                showingCharacterDetail = true
                            }
                        )
                    } else if !recognizedText.isEmpty {
                        Text("Recognized: \(recognizedText)")
                            .font(Font.custom("Georgia", size: 13).italic())
                            .foregroundColor(CJColors.inkMidDynamic)
                            .padding(.horizontal, 16)
                    }

                    Spacer()

                    // Controls
                    ControlsSection(
                        canvasView: $canvasView,
                        onClear: clearCanvas,
                        onAnalyze: { analyzeDrawing() }
                    )
                }
            }
        }
        .sheet(item: $selectedCharacter) { character in
            NavigationView {
                CharacterDetailView(
                    character: character,
                    speechSynthesizer: ChineseSpeechSynthesizer()
                )
            }
            .presentationBackground(CJColors.paperDynamic)
        }
    }

    private func clearCanvas() {
        canvasView.drawing = PKDrawing()
        recognizedText = ""
        recognizedCharacters = []
    }

    private func analyzeDrawing() {
        guard !canvasView.drawing.strokes.isEmpty else { return }

        isRecognizing = true

        handwritingRecognizer.recognizeDrawing(canvasView.drawing) { result in
            DispatchQueue.main.async {
                self.isRecognizing = false

                switch result {
                case .success(let text):
                    self.recognizedText = text
                    self.findMatchingCharacters(for: text)
                case .failure(let error):
                    print("Recognition error: \(error)")
                    self.recognizedText = "Recognition failed"
                }
            }
        }
    }

    private func findMatchingCharacters(for text: String) {
        let database = ChineseCharacterDatabase.shared
        recognizedCharacters = []

        for char in text {
            if let character = database.findCharacter(String(char)) {
                recognizedCharacters.append(character)
            }
        }
    }
}

// MARK: - Rice grid overlay (4-quadrant dashed lines)

private struct RiceGridOverlay: View {
    var body: some View {
        Canvas { ctx, size in
            var p = Path()
            // Vertical center
            p.move(to: CGPoint(x: size.width / 2, y: 8))
            p.addLine(to: CGPoint(x: size.width / 2, y: size.height - 8))
            // Horizontal center
            p.move(to: CGPoint(x: 8, y: size.height / 2))
            p.addLine(to: CGPoint(x: size.width - 8, y: size.height / 2))
            ctx.stroke(p, with: .color(CJColors.ruleDynamic.opacity(0.8)),
                       style: StrokeStyle(lineWidth: 0.5, dash: [5, 4]))
        }
    }
}

// MARK: - Canvas (PencilKit)

struct CanvasView: UIViewRepresentable {
    @Binding var canvasView: PKCanvasView
    let onDrawingChanged: () -> Void

    func makeUIView(context: Context) -> PKCanvasView {
        canvasView.delegate = context.coordinator
        canvasView.tool = PKInkingTool(.pen, color: .black, width: 10)
        canvasView.drawingPolicy = .anyInput
        canvasView.backgroundColor = .clear
        return canvasView
    }

    func updateUIView(_ uiView: PKCanvasView, context: Context) {}

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    class Coordinator: NSObject, PKCanvasViewDelegate {
        let parent: CanvasView
        init(_ parent: CanvasView) { self.parent = parent }

        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.parent.onDrawingChanged()
            }
        }
    }
}

// MARK: - Recognition results

struct RecognitionResultsView: View {
    let characters: [ChineseCharacter]
    let onCharacterSelected: (ChineseCharacter) -> Void

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                ForEach(characters) { character in
                    CharacterResultCard(character: character) {
                        onCharacterSelected(character)
                    }
                }
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 120)
    }
}

struct CharacterResultCard: View {
    let character: ChineseCharacter
    let onTap: () -> Void

    var body: some View {
        VStack(spacing: 6) {
            Text(character.character)
                .font(CJFont.hanLarge(38))
                .foregroundColor(CJColors.inkDynamic)
            PinyinText(text: character.pinyin, size: 12)
            Text(character.meaning)
                .font(Font.custom("Georgia", size: 11).italic())
                .foregroundColor(CJColors.inkMuteDynamic)
                .multilineTextAlignment(.center)
                .lineLimit(2)
        }
        .frame(width: 84)
        .padding(.vertical, 10)
        .cjCard(cornerRadius: 12)
        .onTapGesture { onTap() }
    }
}

// MARK: - Controls

struct ControlsSection: View {
    @Binding var canvasView: PKCanvasView
    let onClear: () -> Void
    let onAnalyze: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Undo — ghost circle
            Button(action: { canvasView.undoManager?.undo() }) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.system(size: 16, weight: .light))
                    .foregroundColor(canvasView.undoManager?.canUndo == true ? CJColors.inkMidDynamic : CJColors.inkFaintDynamic)
                    .frame(width: 36, height: 36)
                    .background(Color.clear)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(
                        canvasView.undoManager?.canUndo == true ? CJColors.ruleDynamic : CJColors.ruleDynamic.opacity(0.4),
                        lineWidth: 0.5))
            }
            .disabled(canvasView.undoManager?.canUndo != true)

            // Redo — ghost circle
            Button(action: { canvasView.undoManager?.redo() }) {
                Image(systemName: "arrow.uturn.forward")
                    .font(.system(size: 16, weight: .light))
                    .foregroundColor(canvasView.undoManager?.canRedo == true ? CJColors.inkMidDynamic : CJColors.inkFaintDynamic)
                    .frame(width: 36, height: 36)
                    .background(Color.clear)
                    .clipShape(Circle())
                    .overlay(Circle().strokeBorder(
                        canvasView.undoManager?.canRedo == true ? CJColors.ruleDynamic : CJColors.ruleDynamic.opacity(0.4),
                        lineWidth: 0.5))
            }
            .disabled(canvasView.undoManager?.canRedo != true)

            Spacer()

            // Clear — ghost pill, vermillion text
            Button(action: onClear) {
                Text("Clear")
                    .font(Font.custom("Georgia", size: 14))
                    .foregroundColor(CJColors.vermillionDynamic)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.clear)
                    .clipShape(Capsule())
                    .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
            }

            // Recognize — vermillion filled pill
            Button(action: onAnalyze) {
                Text("Recognize")
                    .font(Font.custom("Georgia", size: 14))
                    .foregroundColor(CJColors.paperDynamic)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(CJColors.vermillionDynamic)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(CJColors.paperCardDynamic)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
        .padding(.horizontal, 16)
    }
}

struct ToolPickerView: UIViewControllerRepresentable {
    @Binding var canvasView: PKCanvasView
    @Environment(\.dismiss) private var dismiss

    func makeUIViewController(context: Context) -> UIViewController {
        let controller = UIViewController()
        let toolPicker = PKToolPicker()
        toolPicker.setVisible(true, forFirstResponder: canvasView)
        toolPicker.addObserver(canvasView)
        canvasView.becomeFirstResponder()
        controller.view.addSubview(canvasView)
        canvasView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            canvasView.topAnchor.constraint(equalTo: controller.view.safeAreaLayoutGuide.topAnchor),
            canvasView.leadingAnchor.constraint(equalTo: controller.view.leadingAnchor),
            canvasView.trailingAnchor.constraint(equalTo: controller.view.trailingAnchor),
            canvasView.bottomAnchor.constraint(equalTo: controller.view.safeAreaLayoutGuide.bottomAnchor)
        ])
        return controller
    }

    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {}
}

// MARK: - Character Practice View

struct CharacterPracticeView: View {
    let character: ChineseCharacter
    @State private var canvasView = PKCanvasView()
    @State private var acceptedDrawing = PKDrawing()  // accumulates all accepted strokes
    @State private var currentStroke = 0
    @State private var strokeAccuracy: Double = 0.0
    @State private var isComplete = false
    @State private var feedbackState: FeedbackState = .none
    @State private var canvasSize: CGFloat = 0
    @Environment(\.dismiss) private var dismiss

    enum FeedbackState { case none, correct, wrong }

    private var sortedStrokes: [StrokeData] {
        character.strokes.sorted { $0.order < $1.order }
    }

    private var currentExpectedStroke: StrokeData? {
        guard currentStroke < sortedStrokes.count else { return nil }
        return sortedStrokes[currentStroke]
    }

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()

                VStack(spacing: 20) {
                    // Header
                    VStack(spacing: 6) {
                        HStack(spacing: 10) {
                            Text(character.character)
                                .font(Font.custom("Georgia", size: 20))
                                .foregroundColor(CJColors.inkDynamic)
                            PinyinText(text: character.pinyin, size: 16)
                        }
                        Text("Practice")
                            .font(Font.custom("Georgia", size: 13).italic())
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.top, 8)

                    // Progress bar (GeometryReader, 3pt, vermillion fill)
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(CJColors.paperDeepDynamic)
                                .frame(height: 3)
                            Capsule()
                                .fill(CJColors.vermillionDynamic)
                                .frame(
                                    width: character.strokes.count > 0
                                        ? geo.size.width * CGFloat(currentStroke) / CGFloat(character.strokes.count)
                                        : 0,
                                    height: 3
                                )
                        }
                    }
                    .frame(height: 3)
                    .padding(.horizontal, 16)

                    // Practice canvas
                    GeometryReader { geo in
                        let size = min(geo.size.width - 32, 320)
                        ZStack {
                            // Canvas background
                            Rectangle()
                                .fill(CJColors.paperDeepDynamic)
                                .overlay(Rectangle().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))

                            // Stroke guidelines
                            StrokeGuidelineView(character: character, currentStroke: currentStroke, size: size)

                            // Direction arrow for current stroke
                            if let stroke = currentExpectedStroke, canvasSize > 0, !isComplete {
                                StrokeDirectionArrow(stroke: stroke, allStrokes: sortedStrokes, canvasSize: canvasSize)
                                    .allowsHitTesting(false)
                            }

                            // Feedback flash overlay
                            if feedbackState != .none {
                                Rectangle()
                                    .fill(feedbackState == .correct
                                          ? CJColors.mossDynamic.opacity(0.15)
                                          : CJColors.vermillionDynamic.opacity(0.15))
                                    .allowsHitTesting(false)
                                    .transition(.opacity)
                            }

                            // Accepted strokes layer — accumulated user drawings
                            if !acceptedDrawing.strokes.isEmpty {
                                Canvas { ctx, size in
                                    let img = acceptedDrawing.image(from: CGRect(origin: .zero, size: size), scale: 1)
                                    ctx.draw(Image(uiImage: img), in: CGRect(origin: .zero, size: size))
                                }
                                .frame(width: canvasSize, height: canvasSize)
                                .allowsHitTesting(false)
                            }

                            // Drawing canvas — live current stroke only
                            CanvasView(canvasView: $canvasView) { analyzeStroke() }
                                .background(Color.clear)

                            // Current stroke guide ON TOP of user drawing — always visible
                            if !isComplete, let stroke = currentExpectedStroke, canvasSize > 0 {
                                Canvas { ctx, _ in
                                    let allPaths = sortedStrokes.map(\.path)
                                    let centered = SVGPathParser.paths(from: allPaths, canvasSize: canvasSize)
                                    if currentStroke < centered.count {
                                        ctx.fill(centered[currentStroke],
                                                 with: .color(CJColors.vermillionDynamic.opacity(0.5)))
                                    }
                                }
                                .frame(width: canvasSize, height: canvasSize)
                                .allowsHitTesting(false)
                            }

                            // L-bracket corner ornaments
                            CornerOrnaments(cornerRadius: 0)
                                .allowsHitTesting(false)
                        }
                        .frame(width: size, height: size)
                        .frame(maxWidth: .infinity)
                        .position(x: geo.size.width / 2, y: size / 2)
                        .onAppear { canvasSize = size }
                    }
                    .frame(height: 320)
                    .padding(.horizontal, 16)

                    // Accuracy feedback
                    if strokeAccuracy > 0 {
                        AccuracyFeedback(accuracy: strokeAccuracy)
                    }

                    Spacer()

                    // Action buttons
                    HStack(spacing: 12) {
                        // Clear Stroke — ghost hairline pill inkMid
                        Button(L.clearStroke) { clearCurrentStroke() }
                            .font(Font.custom("Georgia", size: 14))
                            .foregroundColor(CJColors.inkMidDynamic)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.clear)
                            .clipShape(Capsule())
                            .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))

                        // Skip Stroke — ghost hairline pill inkMid
                        Button(L.skipStroke) { nextStroke() }
                            .font(Font.custom("Georgia", size: 14))
                            .foregroundColor(CJColors.inkMidDynamic)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(Color.clear)
                            .clipShape(Capsule())
                            .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))

                        if isComplete {
                            // Finish — vermillion filled pill
                            Button(L.finish) { dismiss() }
                                .font(Font.custom("Georgia", size: 14))
                                .foregroundColor(CJColors.paperDynamic)
                                .padding(.horizontal, 16)
                                .padding(.vertical, 9)
                                .background(CJColors.vermillionDynamic)
                                .clipShape(Capsule())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 16)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(L.done) { dismiss() }
                        .font(Font.custom("Georgia", size: 15))
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
        }
    }

    private func analyzeStroke() {
        guard let expected = currentExpectedStroke, canvasSize > 0 else { return }
        let drawing = canvasView.drawing
        guard !drawing.strokes.isEmpty else { return }

        // Get bounding box of user's drawn stroke
        let userBounds = drawing.strokes.last?.renderBounds ?? .zero

        // Get expected stroke bounding box using centered paths
        let allPaths = sortedStrokes.map(\.path)
        let centeredPaths = SVGPathParser.paths(from: allPaths, canvasSize: canvasSize)
        let expectedPath = currentStroke < centeredPaths.count ? centeredPaths[currentStroke] : SVGPathParser.path(from: expected.path, canvasSize: canvasSize)
        let expectedBounds = expectedPath.boundingRect

        guard expectedBounds.width > 0, expectedBounds.height > 0,
              userBounds.width > 0, userBounds.height > 0 else { return }

        // Compare centers — how close is the user's stroke center to expected?
        let userCenter = CGPoint(x: userBounds.midX, y: userBounds.midY)
        let expectedCenter = CGPoint(x: expectedBounds.midX, y: expectedBounds.midY)
        let distance = hypot(userCenter.x - expectedCenter.x, userCenter.y - expectedCenter.y)
        let tolerance = canvasSize * 0.30  // 30% of canvas size

        // Compare direction using median
        let medianPts = SVGPathParser.medianPoints(from: expected.median, allPaths: allPaths, canvasSize: canvasSize)
        var directionScore = 1.0
        if medianPts.count >= 2, let userFirst = drawing.strokes.last?.path.first {
            let expectedStart = medianPts.first!
            let userStartPt = CGPoint(x: userFirst.location.x, y: userFirst.location.y)
            let startDistance = hypot(userStartPt.x - expectedStart.x, userStartPt.y - expectedStart.y)
            directionScore = startDistance < canvasSize * 0.35 ? 1.0 : 0.5
        }

        let centerScore = max(0, 1.0 - distance / tolerance)
        let accuracy = (centerScore * 0.7 + directionScore * 0.3)
        strokeAccuracy = accuracy

        let isCorrect = accuracy >= 0.45

        // Haptic feedback
        if isCorrect {
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        } else {
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        }

        withAnimation(.easeInOut(duration: 0.15)) {
            feedbackState = isCorrect ? .correct : .wrong
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) {
            withAnimation { feedbackState = .none }
            if isCorrect {
                // Accumulate current drawing into accepted layer before clearing
                if !canvasView.drawing.strokes.isEmpty {
                    acceptedDrawing = PKDrawing(strokes: acceptedDrawing.strokes + canvasView.drawing.strokes)
                }
                nextStroke()
                canvasView.drawing = PKDrawing()
                strokeAccuracy = 0.0
            }
        }
    }

    private func clearCurrentStroke() {
        canvasView.drawing = PKDrawing()
        strokeAccuracy = 0.0
    }

    private func nextStroke() {
        if currentStroke < character.strokes.count - 1 {
            currentStroke += 1
        } else {
            isComplete = true
            // Count completed writing session
            let total = UserDefaults.standard.integer(forKey: "totalWritingSessions") + 1
            UserDefaults.standard.set(total, forKey: "totalWritingSessions")
        }
    }
}

// MARK: - Stroke direction arrow

private struct StrokeDirectionArrow: View {
    let stroke: StrokeData
    let allStrokes: [StrokeData]
    let canvasSize: CGFloat

    var body: some View {
        Canvas { ctx, _ in
            let allPaths = allStrokes.sorted { $0.order < $1.order }.map(\.path)
            let pts = SVGPathParser.medianPoints(from: stroke.median, allPaths: allPaths, canvasSize: canvasSize)
            guard pts.count >= 2 else { return }

            let start = pts.first!
            let second = pts[1]

            // Draw pulsing start dot
            let dotRect = CGRect(x: start.x - 8, y: start.y - 8, width: 16, height: 16)
            ctx.fill(Path(ellipseIn: dotRect), with: .color(CJColors.vermillionDynamic.opacity(0.8)))

            // Draw direction arrow line
            var arrow = Path()
            arrow.move(to: start)
            arrow.addLine(to: second)
            ctx.stroke(arrow, with: .color(CJColors.vermillionDynamic.opacity(0.6)),
                       style: StrokeStyle(lineWidth: 2, lineCap: .round, dash: [6, 4]))

            // Arrowhead
            let dx = second.x - start.x
            let dy = second.y - start.y
            let angle = atan2(dy, dx)
            let arrowLen: CGFloat = 10
            let arrowAngle: CGFloat = .pi / 6
            var head = Path()
            head.move(to: second)
            head.addLine(to: CGPoint(
                x: second.x - arrowLen * cos(angle - arrowAngle),
                y: second.y - arrowLen * sin(angle - arrowAngle)
            ))
            head.move(to: second)
            head.addLine(to: CGPoint(
                x: second.x - arrowLen * cos(angle + arrowAngle),
                y: second.y - arrowLen * sin(angle + arrowAngle)
            ))
            ctx.stroke(head, with: .color(CJColors.vermillionDynamic.opacity(0.8)),
                       style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        .frame(width: canvasSize, height: canvasSize)
    }
}

// MARK: - Stroke guideline view

struct StrokeGuidelineView: View {
    let character: ChineseCharacter
    let currentStroke: Int
    let size: CGFloat

    private var sortedStrokes: [StrokeData] {
        character.strokes.sorted { $0.order < $1.order }
    }

    var body: some View {
        ZStack {
            // Rice grid — center cross + diagonals
            Canvas { ctx, s in
                let lineColor = CJColors.ruleDynamic.opacity(0.7)
                let style = StrokeStyle(lineWidth: 0.5, dash: [5, 4])
                var cross = Path()
                cross.move(to: CGPoint(x: s.width / 2, y: 8))
                cross.addLine(to: CGPoint(x: s.width / 2, y: s.height - 8))
                cross.move(to: CGPoint(x: 8, y: s.height / 2))
                cross.addLine(to: CGPoint(x: s.width - 8, y: s.height / 2))
                ctx.stroke(cross, with: .color(lineColor), style: style)
                var diag = Path()
                diag.move(to: CGPoint(x: 8, y: 8))
                diag.addLine(to: CGPoint(x: s.width - 8, y: s.height - 8))
                diag.move(to: CGPoint(x: s.width - 8, y: 8))
                diag.addLine(to: CGPoint(x: 8, y: s.height - 8))
                ctx.stroke(diag, with: .color(lineColor.opacity(0.5)), style: style)
            }
            .frame(width: size, height: size)

            // SVG stroke guidelines — use centered paths
            if !sortedStrokes.isEmpty {
                let centeredPaths = SVGPathParser.paths(from: sortedStrokes.map(\.path), canvasSize: size)
                Canvas { ctx, _ in
                    for (i, path) in centeredPaths.enumerated() {
                        if currentStroke >= sortedStrokes.count || i < currentStroke {
                            // Completed strokes — dark ink
                            ctx.fill(path, with: .color(CJColors.inkDynamic.opacity(0.7)))
                        } else if i == currentStroke {
                            // Current stroke — dark ink (vermillion overlay rendered above canvas separately)
                            ctx.fill(path, with: .color(CJColors.inkDynamic.opacity(0.7)))
                        } else {
                            // Future strokes — faint ghost
                            ctx.fill(path, with: .color(CJColors.ruleDynamic.opacity(0.2)))
                        }
                    }
                }
                .frame(width: size, height: size)
            } else {
                // Fallback ghost text if no stroke data
                Text(character.character)
                    .font(.system(size: size * 0.75, weight: .thin, design: .serif))
                    .foregroundColor(CJColors.inkDynamic.opacity(0.06))
                    .frame(width: size, height: size)
            }

            // Stroke counter badge
            VStack {
                HStack {
                    Spacer()
                    Text("\(currentStroke + 1) / \(character.strokes.count)")
                        .font(.system(size: 10, weight: .semibold, design: .monospaced))
                        .foregroundColor(CJColors.inkSoftDynamic)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(CJColors.paperDeepDynamic)
                        .clipShape(Capsule())
                        .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                        .padding(8)
                }
                Spacer()
            }
            .frame(width: size, height: size)
        }
        .frame(width: size, height: size)
    }
}

// MARK: - Accuracy feedback

struct AccuracyFeedback: View {
    let accuracy: Double

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: accuracyIcon)
                .foregroundColor(accuracyColor)
            Text(accuracyText)
                .font(Font.custom("Georgia", size: 14).italic())
                .foregroundColor(accuracyColor)
            Text("\(Int(accuracy * 100))%")
                .font(Font.custom("Georgia", size: 14))
                .foregroundColor(accuracyColor)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(accuracyColor.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).strokeBorder(accuracyColor.opacity(0.25), lineWidth: 0.5))
        .padding(.horizontal, 16)
    }

    private var accuracyIcon: String {
        accuracy > 0.8 ? "checkmark.circle.fill" : accuracy > 0.6 ? "exclamationmark.circle.fill" : "xmark.circle.fill"
    }

    private var accuracyColor: Color {
        accuracy > 0.8 ? CJColors.mossDynamic : accuracy > 0.6 ? CJColors.vermDimDynamic : CJColors.vermillionDynamic
    }

    private var accuracyText: String {
        accuracy > 0.8 ? "Excellent!" : accuracy > 0.6 ? "Good" : "Try Again"
    }
}

#Preview {
    HandwritingView()
}
