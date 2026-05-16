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
        NavigationView {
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
            .navigationTitle("Handwriting Practice")
            .sheet(isPresented: $showingCharacterDetail) {
                if let character = selectedCharacter {
                    CharacterDetailView(
                        character: character,
                        speechSynthesizer: ChineseSpeechSynthesizer()
                    )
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
        
        // Enable Apple Pencil features
        if #available(iOS 14.0, *) {
            canvasView.drawingPolicy = .pencilOnly
        }
        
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
    @State private var showingToolPicker = false
    
    var body: some View {
        HStack(spacing: 20) {
            // Tool picker button
            Button(action: {
                showingToolPicker.toggle()
            }) {
                Image(systemName: "pencil.tip.crop.circle")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
            
            Spacer()
            
            // Clear button
            Button(action: onClear) {
                HStack {
                    Image(systemName: "trash")
                    Text("Clear")
                }
                .foregroundColor(.red)
            }
            
            // Analyze button
            Button(action: onAnalyze) {
                HStack {
                    Image(systemName: "eye")
                    Text("Recognize")
                }
                .foregroundColor(.blue)
            }
            
            Spacer()
            
            // Undo/Redo buttons
            Button(action: {
                canvasView.undoManager?.undo()
            }) {
                Image(systemName: "arrow.uturn.backward")
                    .font(.title2)
                    .foregroundColor(canvasView.undoManager?.canUndo == true ? .blue : .gray)
            }
            .disabled(canvasView.undoManager?.canUndo != true)
            
            Button(action: {
                canvasView.undoManager?.redo()
            }) {
                Image(systemName: "arrow.uturn.forward")
                    .font(.title2)
                    .foregroundColor(canvasView.undoManager?.canRedo == true ? .blue : .gray)
            }
            .disabled(canvasView.undoManager?.canRedo != true)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemGray6))
        )
        .padding(.horizontal)
        .sheet(isPresented: $showingToolPicker) {
            ToolPickerView(canvasView: $canvasView)
        }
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
                ZStack {
                    // Background guidelines
                    StrokeGuidelineView(character: character, currentStroke: currentStroke)
                    
                    // Drawing canvas
                    CanvasView(canvasView: $canvasView) {
                        analyzeStroke()
                    }
                    .frame(height: 300)
                }
                .background(Color(UIColor.systemGray6))
                .cornerRadius(12)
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
    
    var body: some View {
        ZStack {
            // Grid guidelines
            Path { path in
                // Horizontal lines
                path.move(to: CGPoint(x: 0, y: 150))
                path.addLine(to: CGPoint(x: 300, y: 150))
                
                // Vertical lines
                path.move(to: CGPoint(x: 150, y: 0))
                path.addLine(to: CGPoint(x: 150, y: 300))
            }
            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
            
            // Previous strokes (faded)
            ForEach(0..<min(currentStroke, character.strokes.count), id: \.self) { index in
                StrokeGuideView(stroke: character.strokes[index])
                    .opacity(0.3)
            }
            
            // Current stroke guide
            if currentStroke < character.strokes.count {
                StrokeGuideView(stroke: character.strokes[currentStroke])
                    .opacity(0.6)
                    .animation(.easeInOut(duration: 1.0).repeatForever(), value: currentStroke)
            }
        }
    }
}

struct StrokeGuideView: View {
    let stroke: StrokeData
    
    var body: some View {
        // Simplified stroke guide visualization
        RoundedRectangle(cornerRadius: 2)
            .fill(Color.blue)
            .frame(width: 30, height: 5)
            .position(CGPoint(x: 150, y: 150)) // Centered position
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