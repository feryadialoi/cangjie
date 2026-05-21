//
//  DuplexConversationView.swift
//  cangjie
//
//  Real-time duplex conversation — speak Chinese, see characters appear live,
//  DeepSeek responds with animated character-by-character reveal + TTS.
//

import SwiftUI
import Speech
import AVFoundation
import Combine

// MARK: - Speech recognizer service

class SpeechRecognizer: ObservableObject {
    @Published var transcript: String = ""
    @Published var isRecording: Bool = false
    @Published var isAvailable: Bool = false

    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private let audioEngine = AVAudioEngine()
    private let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "zh-CN"))

    init() {
        requestPermissions()
    }

    private func requestPermissions() {
        SFSpeechRecognizer.requestAuthorization { [weak self] status in
            DispatchQueue.main.async {
                self?.isAvailable = status == .authorized
            }
        }
    }

    func startRecording() {
        guard !isRecording else { return }

        // Configure audio session for recording
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.record, mode: .measurement, options: .duckOthers)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            DispatchQueue.main.async { self.isAvailable = false }
            return
        }

        transcript = ""
        DispatchQueue.main.async { self.isRecording = true }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.requiresOnDeviceRecognition = false
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        // Remove any existing tap before adding new one
        inputNode.removeTap(onBus: 0)
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            self?.recognitionRequest?.append(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            stopRecording()
            return
        }

        recognitionTask = recognizer?.recognitionTask(with: request) { [weak self] result, error in
            guard let self else { return }
            if let result {
                DispatchQueue.main.async {
                    self.transcript = result.bestTranscription.formattedString
                }
            }
            if error != nil || result?.isFinal == true {
                self.stopRecording()
            }
        }
    }

    func stopRecording() {
        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
        // Restore audio session for playback
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        DispatchQueue.main.async { self.isRecording = false }
    }
}

// MARK: - Duplex message model

struct DuplexMessage: Identifiable {
    let id = UUID()
    let role: String      // "user" | "assistant"
    let text: String
    var revealed: Int     // for assistant: how many chars revealed so far
    var isAnimating: Bool
}

// MARK: - Main view

struct DuplexConversationView: View {
    let scenario: StoryScenario
    @Environment(\.dismiss) private var dismiss

    @StateObject private var speechRecognizer = SpeechRecognizer()
    @StateObject private var speech = ChineseSpeechSynthesizer()
    @State private var messages: [DuplexMessage] = []
    @State private var isThinking = false
    @State private var animationTimer: Timer? = nil
    @State private var currentAnimatingId: UUID? = nil
    @State private var errorMessage: String? = nil
    @State private var showPinyin = false

    private var canSpeak: Bool {
        !speechRecognizer.isRecording && !isThinking && currentAnimatingId == nil
    }

    var body: some View {
        NavigationView {
            ZStack {
                CJColors.paperDynamic.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Scenario pill
                    HStack(spacing: 8) {
                        Image(systemName: scenario.icon)
                            .font(.system(size: 13))
                            .foregroundColor(CJColors.vermillionDynamic)
                        Text(scenario.title)
                            .font(Font.custom("Georgia", size: 14))
                            .foregroundColor(CJColors.inkDynamic)
                        Text("·")
                            .foregroundColor(CJColors.inkFaintDynamic)
                        Text(scenario.titleChinese)
                            .font(CJFont.hanSmall(13))
                            .foregroundColor(CJColors.inkMuteDynamic)
                        Spacer()
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(CJColors.paperCardDynamic)

                    HairlineRule()

                    // Messages
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 16) {
                                ForEach(messages) { msg in
                                    DuplexBubble(message: msg, showPinyin: showPinyin)
                                        .id(msg.id)
                                }

                                // Live transcript while recording
                                if speechRecognizer.isRecording && !speechRecognizer.transcript.isEmpty {
                                    LiveTranscriptBubble(text: speechRecognizer.transcript)
                                        .id("live")
                                }

                                if isThinking {
                                    ThinkingBubble()
                                        .id("thinking")
                                }

                                if let error = errorMessage {
                                    Text(error)
                                        .font(.system(size: 12))
                                        .foregroundColor(CJColors.vermillionDynamic)
                                        .padding(.horizontal, 20)
                                        .id("error")
                                }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                        }
                        .onChange(of: messages.count) { _ in
                            scrollToBottom(proxy: proxy)
                        }
                        .onChange(of: speechRecognizer.transcript) { _ in
                            scrollToBottom(proxy: proxy)
                        }
                        .onChange(of: isThinking) { _ in
                            scrollToBottom(proxy: proxy)
                        }
                    }

                    HairlineRule()

                    // Mic button area
                    VStack(spacing: 12) {
                        if speechRecognizer.isRecording {
                            Text(speechRecognizer.transcript.isEmpty ? "Listening…" : speechRecognizer.transcript)
                                .font(CJFont.hanSmall(16))
                                .foregroundColor(CJColors.inkDynamic)
                                .multilineTextAlignment(.center)
                                .lineLimit(3)
                                .padding(.horizontal, 20)
                                .transition(.opacity)
                        }

                        HStack(spacing: 24) {
                            // Reset button
                            Button {
                                resetConversation()
                            } label: {
                                Image(systemName: "arrow.counterclockwise")
                                    .font(.system(size: 16))
                                    .foregroundColor(CJColors.inkMidDynamic)
                                    .frame(width: 44, height: 44)
                                    .background(Color.clear)
                                    .clipShape(Circle())
                                    .overlay(Circle().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                            }
                            .disabled(!canSpeak)

                            // Main mic button — hold to speak
                            MicButton(
                                isRecording: speechRecognizer.isRecording,
                                isDisabled: !canSpeak && !speechRecognizer.isRecording
                            ) {
                                if speechRecognizer.isRecording {
                                    finishSpeaking()
                                } else {
                                    startSpeaking()
                                }
                            }

                            // Spacer for symmetry
                            Color.clear.frame(width: 44, height: 44)
                        }

                        Text(speechRecognizer.isRecording ? "Tap to send" : (canSpeak ? "Tap to speak" : "Wait…"))
                            .font(.system(size: 11))
                            .foregroundColor(CJColors.inkFaintDynamic)
                    }
                    .padding(.vertical, 16)
                    .background(CJColors.paperDynamic)
                }
            }
            .navigationTitle("")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        withAnimation(.easeInOut(duration: 0.15)) { showPinyin.toggle() }
                    } label: {
                        HStack(spacing: 3) {
                            Text("pīn")
                                .font(.system(size: 10))
                            Text("拼")
                                .font(CJFont.hanSmall(14))
                        }
                        .foregroundColor(showPinyin ? CJColors.vermillionDynamic : CJColors.inkMuteDynamic)
                    }
                }
            }
        }
        .navigationViewStyle(.stack)
        .onAppear { startConversation() }
        .onDisappear {
            speechRecognizer.stopRecording()
            animationTimer?.invalidate()
        }
    }

    // MARK: - Conversation flow

    private func startConversation() {
        let opening = DuplexMessage(
            role: "assistant",
            text: scenario.openingLine,
            revealed: 0,
            isAnimating: true
        )
        messages = [opening]
        animateLastAssistantMessage()
    }

    private func resetConversation() {
        speechRecognizer.stopRecording()
        animationTimer?.invalidate()
        currentAnimatingId = nil
        isThinking = false
        errorMessage = nil
        startConversation()
    }

    private func startSpeaking() {
        guard speechRecognizer.isAvailable else {
            errorMessage = "Speech recognition not available. Check permissions in Settings."
            return
        }
        errorMessage = nil
        speechRecognizer.startRecording()
    }

    private func finishSpeaking() {
        speechRecognizer.stopRecording()
        let text = speechRecognizer.transcript.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return }

        // Add user message
        messages.append(DuplexMessage(role: "user", text: text, revealed: text.count, isAnimating: false))
        fetchAIResponse(userText: text)
    }

    private func fetchAIResponse(userText: String) {
        isThinking = true
        errorMessage = nil

        var apiMessages: [DeepSeekMessage] = [
            DeepSeekMessage(role: "system", content: scenario.systemPrompt)
        ]
        for msg in messages where msg.role != "user" || msg.text != userText {
            apiMessages.append(DeepSeekMessage(role: msg.role, content: msg.text))
        }
        apiMessages.append(DeepSeekMessage(role: "user", content: userText))

        DeepSeekService.shared.chat(messages: apiMessages) { result in
            DispatchQueue.main.async {
                self.isThinking = false
                switch result {
                case .success(let reply):
                    let msg = DuplexMessage(role: "assistant", text: reply, revealed: 0, isAnimating: true)
                    self.messages.append(msg)
                    self.animateLastAssistantMessage()
                case .failure(let error):
                    self.errorMessage = error.localizedDescription
                }
            }
        }
    }

    // MARK: - Character-by-character animation

    private func animateLastAssistantMessage() {
        guard let idx = messages.indices.last,
              messages[idx].role == "assistant" else { return }

        let msgId = messages[idx].id
        currentAnimatingId = msgId
        let fullText = messages[idx].text
        let chars = Array(fullText)
        var charIndex = 0

        // Speak the full response
        speech.speak(fullText)

        // Reveal one character every ~80ms
        animationTimer = Timer.scheduledTimer(withTimeInterval: 0.08, repeats: true) { [self] timer in
            guard charIndex < chars.count else {
                timer.invalidate()
                DispatchQueue.main.async {
                    if let i = self.messages.firstIndex(where: { $0.id == msgId }) {
                        self.messages[i].isAnimating = false
                        self.messages[i].revealed = chars.count
                    }
                    self.currentAnimatingId = nil
                }
                return
            }
            charIndex += 1
            DispatchQueue.main.async {
                if let i = self.messages.firstIndex(where: { $0.id == msgId }) {
                    self.messages[i].revealed = charIndex
                }
            }
        }
    }

    private func scrollToBottom(proxy: ScrollViewProxy) {
        withAnimation {
            if isThinking { proxy.scrollTo("thinking", anchor: .bottom) }
            else if let last = messages.last { proxy.scrollTo(last.id, anchor: .bottom) }
        }
    }
}

// MARK: - Duplex bubble (character-by-character reveal)

private struct DuplexBubble: View {
    let message: DuplexMessage
    let showPinyin: Bool
    private let db = ChineseCharacterDatabase.shared

    private var isUser: Bool { message.role == "user" }
    private var displayChars: [String] {
        let chars = Array(message.text)
        let count = min(message.revealed, chars.count)
        return chars.prefix(count).map { String($0) }
    }

    private func isCJK(_ s: String) -> Bool {
        guard let v = s.unicodeScalars.first?.value else { return false }
        return (0x4E00...0x9FFF).contains(v) || (0x3400...0x4DBF).contains(v)
    }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 60) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                // Bubble content
                Group {
                    if showPinyin {
                        // Ruby-style: pinyin above each CJK character
                        FlowLayout(spacing: 2) {
                            ForEach(Array(displayChars.enumerated()), id: \.offset) { _, char in
                                if isCJK(char) {
                                    VStack(spacing: 1) {
                                        Text(db.findCharacter(char)?.pinyin ?? "")
                                            .font(.system(size: 9))
                                            .foregroundColor(isUser
                                                ? CJColors.paperDynamic.opacity(0.8)
                                                : CJColors.vermillionDynamic)
                                            .lineLimit(1)
                                        Text(char)
                                            .font(CJFont.hanSmall(18))
                                            .foregroundColor(isUser ? CJColors.paperDynamic : CJColors.inkDynamic)
                                    }
                                } else {
                                    Text(char)
                                        .font(CJFont.hanSmall(18))
                                        .foregroundColor(isUser ? CJColors.paperDynamic : CJColors.inkDynamic)
                                        .padding(.top, 12)
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                    } else {
                        Text(displayChars.joined())
                            .font(CJFont.hanSmall(18))
                            .foregroundColor(isUser ? CJColors.paperDynamic : CJColors.inkDynamic)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 10)
                    }
                }
                .background(isUser ? CJColors.vermillionDynamic : CJColors.paperCardDynamic)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(isUser ? Color.clear : CJColors.ruleDynamic, lineWidth: 0.5)
                )

                // Cursor blink while animating
                if message.isAnimating {
                    Rectangle()
                        .fill(CJColors.vermillionDynamic)
                        .frame(width: 2, height: 18)
                        .opacity(0.8)
                }
            }

            if !isUser { Spacer(minLength: 60) }
        }
    }
}

// MARK: - Live transcript bubble

private struct LiveTranscriptBubble: View {
    let text: String

    var body: some View {
        HStack {
            Spacer(minLength: 60)
            Text(text)
                .font(CJFont.hanSmall(18))
                .foregroundColor(CJColors.paperDynamic.opacity(0.8))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(CJColors.vermillionDynamic.opacity(0.6))
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .strokeBorder(CJColors.vermillionDynamic, lineWidth: 1)
                )
        }
    }
}

// MARK: - Thinking bubble

private struct ThinkingBubble: View {
    @State private var dot = 0
    private let timer = Timer.publish(every: 0.4, on: .main, in: .common).autoconnect()

    var body: some View {
        HStack {
            Text(["●○○", "○●○", "○○●"][dot])
                .font(.system(size: 16, design: .monospaced))
                .foregroundColor(CJColors.inkMuteDynamic)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(CJColors.paperCardDynamic)
                .clipShape(RoundedRectangle(cornerRadius: 16))
                .overlay(RoundedRectangle(cornerRadius: 16)
                    .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
            Spacer(minLength: 60)
        }
        .onReceive(timer) { _ in dot = (dot + 1) % 3 }
    }
}

// MARK: - Mic button

private struct MicButton: View {
    let isRecording: Bool
    let isDisabled: Bool
    let action: () -> Void

    @State private var scale: CGFloat = 1.0

    var body: some View {
        Button(action: action) {
            ZStack {
                // Pulse ring when recording
                if isRecording {
                    Circle()
                        .stroke(CJColors.vermillionDynamic.opacity(0.3), lineWidth: 8)
                        .frame(width: 80, height: 80)
                        .scaleEffect(scale)
                        .animation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true), value: scale)
                        .onAppear { scale = 1.3 }
                        .onDisappear { scale = 1.0 }
                }

                Circle()
                    .fill(isRecording ? CJColors.vermillionDynamic : CJColors.inkDynamic)
                    .frame(width: 64, height: 64)
                    .opacity(isDisabled ? 0.4 : 1.0)

                Image(systemName: isRecording ? "stop.fill" : "mic.fill")
                    .font(.system(size: 24, weight: .medium))
                    .foregroundColor(CJColors.paperDynamic)
            }
        }
        .disabled(isDisabled)
    }
}
