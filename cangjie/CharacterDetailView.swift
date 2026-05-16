//
//  CharacterDetailView.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import SwiftUI

struct CharacterDetailView: View {
    let character: ChineseCharacter
    let speechSynthesizer: ChineseSpeechSynthesizer
    @State private var showingStrokeOrder = false
    @State private var currentStroke = 0
    @State private var isPlaying = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    // Main character display
                    CharacterDisplaySection(
                        character: character,
                        speechSynthesizer: speechSynthesizer
                    )
                    
                    // Stroke order section
                    StrokeOrderSection(
                        character: character,
                        showingStrokeOrder: $showingStrokeOrder,
                        currentStroke: $currentStroke,
                        isPlaying: $isPlaying
                    )
                    
                    // Information sections
                    CharacterInfoSection(character: character)
                    
                    // Examples section
                    ExamplesSection(
                        examples: character.examples,
                        speechSynthesizer: speechSynthesizer
                    )
                    
                    // Practice button
                    PracticeButton(character: character)
                }
                .padding()
            }
            .navigationTitle("Character Details")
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
}

struct CharacterDisplaySection: View {
    let character: ChineseCharacter
    let speechSynthesizer: ChineseSpeechSynthesizer
    
    var body: some View {
        VStack(spacing: 16) {
            // Large character display
            Text(character.character)
                .font(.system(size: 120, weight: .light, design: .serif))
                .foregroundColor(.primary)
                .padding()
                .background(
                    RoundedRectangle(cornerRadius: 16)
                        .fill(Color(UIColor.systemGray6))
                        .shadow(radius: 2)
                )
            
            // Pinyin and meaning
            VStack(spacing: 8) {
                HStack {
                    Text(character.pinyin)
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.blue)
                    
                    Button(action: {
                        speechSynthesizer.speakPinyin(character.pinyin)
                    }) {
                        Image(systemName: "speaker.wave.2.fill")
                            .foregroundColor(.blue)
                    }
                }
                
                Text(character.meaning)
                    .font(.title3)
                    .foregroundColor(.secondary)
            }
            
            // Audio controls
            HStack(spacing: 20) {
                Button(action: {
                    speechSynthesizer.speak(character.character)
                }) {
                    HStack {
                        Image(systemName: "play.circle.fill")
                        Text("Chinese")
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(20)
                }
                
                Button(action: {
                    speechSynthesizer.speakPinyin(character.pinyin)
                }) {
                    HStack {
                        Image(systemName: "play.circle.fill")
                        Text("Pinyin")
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(20)
                }
            }
            
            // Difficulty badge
            HStack {
                Image(systemName: "star.fill")
                    .foregroundColor(character.difficulty.color)
                Text(character.difficulty.rawValue)
                    .fontWeight(.semibold)
                    .foregroundColor(character.difficulty.color)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 4)
            .background(
                Capsule()
                    .fill(character.difficulty.color.opacity(0.2))
            )
        }
    }
}

struct StrokeOrderSection: View {
    let character: ChineseCharacter
    @Binding var showingStrokeOrder: Bool
    @Binding var currentStroke: Int
    @Binding var isPlaying: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Stroke Order")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button(action: {
                    showingStrokeOrder.toggle()
                    if !showingStrokeOrder {
                        currentStroke = 0
                        isPlaying = false
                    }
                }) {
                    Text(showingStrokeOrder ? "Hide" : "Show")
                        .foregroundColor(.blue)
                }
            }
            
            if showingStrokeOrder {
                StrokeOrderVisualization(
                    strokes: character.strokes,
                    currentStroke: $currentStroke,
                    isPlaying: $isPlaying
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemGray6))
        )
    }
}

struct StrokeOrderVisualization: View {
    let strokes: [StrokeData]
    @Binding var currentStroke: Int
    @Binding var isPlaying: Bool
    @State private var timer: Timer?
    
    var body: some View {
        VStack(spacing: 16) {
            // Stroke visualization canvas
            ZStack {
                Rectangle()
                    .fill(Color.white)
                    .frame(height: 200)
                    .overlay(
                        Rectangle()
                            .stroke(Color.gray.opacity(0.3), lineWidth: 1)
                    )
                    .overlay(
                        // Grid lines for character guides
                        Path { path in
                            // Horizontal center line
                            path.move(to: CGPoint(x: 0, y: 100))
                            path.addLine(to: CGPoint(x: 200, y: 100))
                            
                            // Vertical center line
                            path.move(to: CGPoint(x: 100, y: 0))
                            path.addLine(to: CGPoint(x: 100, y: 200))
                        }
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                    )
                
                // Display strokes up to current stroke
                ForEach(0..<min(currentStroke + 1, strokes.count), id: \.self) { index in
                    StrokeView(stroke: strokes[index], isActive: index == currentStroke)
                }
            }
            .frame(width: 200, height: 200)
            .cornerRadius(8)
            
            // Stroke information
            if currentStroke < strokes.count {
                VStack(spacing: 8) {
                    Text("Stroke \(currentStroke + 1) of \(strokes.count)")
                        .font(.headline)
                    
                    Text("Type: \(strokes[currentStroke].type.description)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            // Controls
            HStack(spacing: 20) {
                Button(action: {
                    if currentStroke > 0 {
                        currentStroke -= 1
                    }
                }) {
                    Image(systemName: "chevron.left.circle.fill")
                        .font(.title2)
                        .foregroundColor(currentStroke > 0 ? .blue : .gray)
                }
                .disabled(currentStroke == 0)
                
                Button(action: {
                    togglePlayback()
                }) {
                    Image(systemName: isPlaying ? "pause.circle.fill" : "play.circle.fill")
                        .font(.title)
                        .foregroundColor(.blue)
                }
                
                Button(action: {
                    if currentStroke < strokes.count - 1 {
                        currentStroke += 1
                    }
                }) {
                    Image(systemName: "chevron.right.circle.fill")
                        .font(.title2)
                        .foregroundColor(currentStroke < strokes.count - 1 ? .blue : .gray)
                }
                .disabled(currentStroke >= strokes.count - 1)
                
                Button(action: {
                    currentStroke = 0
                    isPlaying = false
                }) {
                    Image(systemName: "arrow.counterclockwise.circle.fill")
                        .font(.title2)
                        .foregroundColor(.orange)
                }
            }
        }
    }
    
    private func togglePlayback() {
        if isPlaying {
            stopPlayback()
        } else {
            startPlayback()
        }
    }
    
    private func startPlayback() {
        isPlaying = true
        currentStroke = 0
        
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            if currentStroke < strokes.count - 1 {
                currentStroke += 1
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

struct StrokeView: View {
    let stroke: StrokeData
    let isActive: Bool
    
    var body: some View {
        // Simplified stroke visualization
        // In a real app, this would parse and render SVG paths
        RoundedRectangle(cornerRadius: 2)
            .fill(isActive ? Color.red : Color.black)
            .frame(width: strokeWidth, height: strokeHeight)
            .position(strokePosition)
            .opacity(isActive ? 1.0 : 0.7)
            .scaleEffect(isActive ? 1.1 : 1.0)
            .animation(.easeInOut(duration: 0.3), value: isActive)
    }
    
    private var strokeWidth: CGFloat {
        switch stroke.type {
        case .horizontal: return 40
        case .vertical: return 8
        case .leftFalling, .rightFalling: return 30
        case .turning: return 25
        }
    }
    
    private var strokeHeight: CGFloat {
        switch stroke.type {
        case .horizontal: return 8
        case .vertical: return 40
        case .leftFalling, .rightFalling: return 30
        case .turning: return 25
        }
    }
    
    private var strokePosition: CGPoint {
        // Simplified positioning based on stroke order
        let baseX: CGFloat = 100
        let baseY: CGFloat = 100
        let offset: CGFloat = CGFloat(stroke.order) * 5
        
        return CGPoint(
            x: baseX + offset,
            y: baseY + offset
        )
    }
}

struct CharacterInfoSection: View {
    let character: ChineseCharacter
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Character Information")
                .font(.title2)
                .fontWeight(.semibold)
            
            VStack(spacing: 12) {
                InfoRow(title: "Strokes", value: "\(character.strokes.count)")
                InfoRow(title: "Radicals", value: character.radicals.joined(separator: ", "))
                InfoRow(title: "Difficulty", value: character.difficulty.rawValue)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemGray6))
        )
    }
}

struct InfoRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            Spacer()
            Text(value)
                .fontWeight(.semibold)
        }
    }
}

struct ExamplesSection: View {
    let examples: [String]
    let speechSynthesizer: ChineseSpeechSynthesizer
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Example Usage")
                .font(.title2)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(examples, id: \.self) { example in
                    Button(action: {
                        speechSynthesizer.speak(example)
                    }) {
                        Text(example)
                            .font(.title3)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color.blue.opacity(0.1))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                                    )
                            )
                    }
                    .buttonStyle(PlainButtonStyle())
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(UIColor.systemGray6))
        )
    }
}

struct PracticeButton: View {
    let character: ChineseCharacter
    @State private var isShowingPractice = false
    
    var body: some View {
        Button(action: {
            isShowingPractice = true
        }) {
            HStack {
                Image(systemName: "pencil.and.scribble")
                Text("Practice Writing")
            }
            .font(.headline)
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                LinearGradient(
                    colors: [.blue, .purple],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .cornerRadius(12)
        }
        .sheet(isPresented: $isShowingPractice) {
            CharacterPracticeView(character: character)
        }
    }
}

#Preview {
    CharacterDetailView(
        character: ChineseCharacterDatabase.shared.characters[0],
        speechSynthesizer: ChineseSpeechSynthesizer()
    )
}