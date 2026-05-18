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
        VStack(spacing: 0) {
            Text("Handwriting")
                .font(.largeTitle).bold()
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 4)

            VStack(spacing: 0) {
                // Canvas area
                CanvasView(canvasView: $canvasView, onDrawingChanged: analyzeDrawing)
                    .frame(maxWidth: .infinity)
                    .frame(height: 300)
                    .background(Color(UIColor.systemGray6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .padding()
                
                // Recognition results
                if isRecognizing {
                    ProgressView("Recognizing...")
                        .padding()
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
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 8)
                                .fill(Color.yellow.opacity(0.2))
                        )
                        .padding(.horizontal)
                }
                
                Spacer()
                
                // Controls
                ControlsSection(
                    canvasView: $canvasView,
                    onClear: clearCanvas,
                    onAnalyze: { analyzeDrawing() }
                )
            }
            .sheet(isPresented: $showingCharacterDetail) {
                if let character = selectedCharacter {
                    NavigationView {
                        CharacterDetailView(
                            character: character,
                            speechSynthesizer: ChineseSpeechSynthesizer()
                        )
                    }
                    .presentationBackground(Color(UIColor.systemGroupedBackground))
                }
            }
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
    
    func updateUIView(_ uiView: PKCanvasView, context: Context) {
        // Update if needed
    }
    
    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }
    
    class Coordinator: NSObject, PKCanvasViewDelegate {
        let parent: CanvasView
        
        init(_ parent: CanvasView) {
            self.parent = parent
        }
        
        func canvasViewDrawingDidChange(_ canvasView: PKCanvasView) {
            // Delay recognition to avoid calling it too frequently
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.parent.onDrawingChanged()
            }
        }
    }
}

struct RecognitionResultsView: View {
    let characters: [ChineseCharacter]
    let onCharacterSelected: (ChineseCharacter) -> Void
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 16) {
                ForEach(characters) { character in
                    CharacterResultCard(character: character) {
                        onCharacterSelected(character)
                    }
                }
            }
            .padding(.horizontal)
        }
        .frame(height: 120)
    }
}

struct CharacterResultCard: View {
    let character: ChineseCharacter
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            Text(character.character)
                .font(.system(size: 40, weight: .light, design: .serif))
                .foregroundColor(.primary)
            
            Text(character.pinyin)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.blue)
            
            Text(character.meaning)
                .font(.caption2)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(width: 80)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.white)
                .shadow(radius: 2)
        )
        .onTapGesture {
            onTap()
        }
    }
}

struct ControlsSection: View {
    @Binding var canvasView: PKCanvasView
    let onClear: () -> Void
    let onAnalyze: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            // Undo
            Button(action: { canvasView.undoManager?.undo() }) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.title3)
                    .foregroundColor(canvasView.undoManager?.canUndo == true ? .blue : .gray)
            }
            .disabled(canvasView.undoManager?.canUndo != true)

            // Redo
            Button(action: { canvasView.undoManager?.redo() }) {
                Image(systemName: "arrow.uturn.forward")
                    .font(.title3)
                    .foregroundColor(canvasView.undoManager?.canRedo == true ? .blue : .gray)
            }
            .disabled(canvasView.undoManager?.canRedo != true)

            Spacer()

            // Clear button
            Button(action: onClear) {
                Label("Clear", systemImage: "trash")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.red)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.red.opacity(0.1))
                    .clipShape(Capsule())
            }

            // Recognize button
            Button(action: onAnalyze) {
                Label("Recognize", systemImage: "eye")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .clipShape(Capsule())
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(Color(UIColor.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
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
    
    func updateUIViewController(_ uiViewController: UIViewController, context: Context) {
        // Update if needed
    }
}

// Character Practice View for guided practice
struct CharacterPracticeView: View {
    let character: ChineseCharacter
    @State private var canvasView = PKCanvasView()
    @State private var currentStroke = 0
    @State private var strokeAccuracy: Double = 0.0
    @State private var isComplete = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Character to practice
                Text("Practice: \(character.character)")
                    .font(.title)
                    .fontWeight(.bold)
                
                Text(character.pinyin)
                    .font(.title2)
                    .foregroundColor(.blue)
                
                // Progress indicator
                ProgressView(
                    "Stroke \(currentStroke + 1) of \(character.strokes.count)",
                    value: Double(currentStroke),
                    total: Double(character.strokes.count)
                )
                .padding(.horizontal)
                
                // Practice canvas with stroke guidelines
                GeometryReader { geo in
                    let size = min(geo.size.width, 320)
                    ZStack {
                        // Grid background
                        StrokeGuidelineView(character: character, currentStroke: currentStroke, size: size)

                        // Drawing canvas on top
                        CanvasView(canvasView: $canvasView) {
                            analyzeStroke()
                        }
                        .background(Color.clear)
                    }
                    .frame(width: size, height: size)
                    .background(Color(UIColor.systemGray6))
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.gray.opacity(0.2), lineWidth: 1)
                    )
                    .frame(maxWidth: .infinity)
                    .position(x: geo.size.width / 2, y: size / 2)
                }
                .frame(height: 320)
                .padding(.horizontal)
                
                // Accuracy feedback
                if strokeAccuracy > 0 {
                    AccuracyFeedback(accuracy: strokeAccuracy)
                }
                
                Spacer()
                
                // Controls
                HStack(spacing: 20) {
                    Button("Clear Stroke") {
                        clearCurrentStroke()
                    }
                    .foregroundColor(.orange)
                    
                    Button("Skip Stroke") {
                        nextStroke()
                    }
                    .foregroundColor(.blue)
                    
                    if isComplete {
                        Button("Finish") {
                            dismiss()
                        }
                        .foregroundColor(.green)
                        .fontWeight(.semibold)
                    }
                }
                .padding()
            }
            .navigationTitle("Practice Mode")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func analyzeStroke() {
        // Simplified stroke analysis
        // In a real app, this would use more sophisticated algorithms
        let drawing = canvasView.drawing
        if !drawing.strokes.isEmpty {
            strokeAccuracy = Double.random(in: 0.6...1.0) // Placeholder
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
        }
    }
}

struct StrokeGuidelineView: View {
    let character: ChineseCharacter
    let currentStroke: Int
    let size: CGFloat

    var body: some View {
        ZStack {
            // Ghost character as shadow guide
            Text(character.character)
                .font(.system(size: size * 0.75, weight: .thin, design: .serif))
                .foregroundColor(Color.blue.opacity(0.08))
                .frame(width: size, height: size)

            // Center cross grid lines
            Path { path in
                path.move(to: CGPoint(x: size / 2, y: 8))
                path.addLine(to: CGPoint(x: size / 2, y: size - 8))
                path.move(to: CGPoint(x: 8, y: size / 2))
                path.addLine(to: CGPoint(x: size - 8, y: size / 2))
            }
            .stroke(Color.gray.opacity(0.2), style: StrokeStyle(lineWidth: 1, dash: [6, 4]))

            // Diagonal guide lines
            Path { path in
                path.move(to: CGPoint(x: 8, y: 8))
                path.addLine(to: CGPoint(x: size - 8, y: size - 8))
                path.move(to: CGPoint(x: size - 8, y: 8))
                path.addLine(to: CGPoint(x: 8, y: size - 8))
            }
            .stroke(Color.gray.opacity(0.1), style: StrokeStyle(lineWidth: 1, dash: [4, 6]))

            // Stroke order number badge
            VStack {
                HStack {
                    Spacer()
                    Text("\(currentStroke + 1) / \(character.strokes.count)")
                        .font(.caption2)
                        .fontWeight(.semibold)
                        .foregroundColor(.white)
                        .padding(.horizontal, 7)
                        .padding(.vertical, 3)
                        .background(Color.blue.opacity(0.7))
                        .clipShape(Capsule())
                        .padding(8)
                }
                Spacer()
            }
            .frame(width: size, height: size)
        }
        .frame(width: size, height: size)
    }
}

struct AccuracyFeedback: View {
    let accuracy: Double
    
    var body: some View {
        HStack {
            Image(systemName: accuracyIcon)
                .foregroundColor(accuracyColor)
            
            Text(accuracyText)
                .fontWeight(.semibold)
                .foregroundColor(accuracyColor)
            
            Text("\(Int(accuracy * 100))%")
                .fontWeight(.bold)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 8)
                .fill(accuracyColor.opacity(0.1))
        )
    }
    
    private var accuracyIcon: String {
        if accuracy > 0.8 { return "checkmark.circle.fill" }
        else if accuracy > 0.6 { return "exclamationmark.circle.fill" }
        else { return "xmark.circle.fill" }
    }
    
    private var accuracyColor: Color {
        if accuracy > 0.8 { return .green }
        else if accuracy > 0.6 { return .orange }
        else { return .red }
    }
    
    private var accuracyText: String {
        if accuracy > 0.8 { return "Excellent!" }
        else if accuracy > 0.6 { return "Good" }
        else { return "Try Again" }
    }
}

#Preview {
    HandwritingView()
}