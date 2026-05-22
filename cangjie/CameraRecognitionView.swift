//
//  CameraRecognitionView.swift
//  cangjie
//

import SwiftUI
import Vision
import AVFoundation
import Combine

struct CameraRecognitionView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var cameraViewModel = CameraViewModel()
    @StateObject private var speechSynthesizer = ChineseSpeechSynthesizer()
    @ObservedObject private var database = ChineseCharacterDatabase.shared

    @State private var recognizedCharacters: [RecognitionResult] = []
    @State private var selectedCharacter: ChineseCharacter?
    @State private var pickedCharacter: String? = nil
    @State private var showingHistory = false
    @State private var showingAnalysis = false
    @State private var analysisText: String = ""
    @State private var isAnalyzing = false
    @State private var previewView: PreviewUIView? = nil
    private let scanHistory = ScanHistoryStore.shared

    private var pickedResult: RecognitionResult? {
        recognizedCharacters.first { $0.character.character == pickedCharacter }
    }

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .bottom) {
                // ── Dark camera background ──────────────────────────────
                Color.black.ignoresSafeArea()
                CameraPreviewView(session: cameraViewModel.session) { view in
                    previewView = view
                }
                .ignoresSafeArea()

                // Faint hanzi watermark
                Text("月山水")
                    .font(CJFont.hanLarge(220))
                    .foregroundColor(Color.white.opacity(0.06))
                    .allowsHitTesting(false)

                // ── Viewfinder corners ──────────────────────────────────
                let vfPadH: CGFloat = geo.size.width * 0.08
                let vfTop:  CGFloat = geo.size.height * 0.20
                let vfBot:  CGFloat = geo.size.height * 0.34
                ViewfinderCorners()
                    .frame(width: geo.size.width - vfPadH * 2,
                           height: geo.size.height - vfTop - vfBot)
                    .position(x: geo.size.width / 2,
                              y: vfTop + (geo.size.height - vfTop - vfBot) / 2)

                // ── Detection overlays — single full-screen layer ────────
                DetectionOverlay(
                    results: recognizedCharacters,
                    frameSize: geo.size,
                    previewView: previewView,
                    pickedCharacter: pickedCharacter,
                    onTap: { result in
                        withAnimation(.easeInOut(duration: 0.15)) {
                            pickedCharacter = result.character.character
                        }
                        speechSynthesizer.speak(result.character.character)
                        scanHistory.record(result.character)
                    }
                )
                .frame(width: geo.size.width, height: geo.size.height)
                .position(x: geo.size.width / 2, y: geo.size.height / 2)

                // ── Top bar ─────────────────────────────────────────────
                VStack {
                    HStack {
                        // X button
                        ScanGhostButton {
                            Image(systemName: "xmark")
                                .font(.system(size: 15, weight: .medium))
                        } onTap: {
                            dismiss()
                        }
                        Spacer()
                        // Status pill
                        HStack(spacing: 6) {
                            Circle()
                                .fill(Color(hex: "#E5604E"))
                                .frame(width: 6, height: 6)
                                .shadow(color: Color(hex: "#E5604E"), radius: 4)
                            Text("SCANNING · \(recognizedCharacters.count) FOUND")
                                .font(.system(size: 10, weight: .semibold))
                                .kerning(1.8)
                                .foregroundColor(Color(hex: "#E5DCC6"))
                        }
                        .padding(.horizontal, 12).padding(.vertical, 7)
                        .background(Color(hex: "#14100A").opacity(0.65))
                        .clipShape(Capsule())
                        Spacer()
                        // Analyze button — AI contextual analysis
                        ScanGhostButton {
                            Group {
                                if isAnalyzing {
                                    ProgressView()
                                        .tint(Color(hex: "#E5DCC6"))
                                        .frame(width: 15, height: 15)
                                } else {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 15, weight: .medium))
                                }
                            }
                        } onTap: {
                            analyzeCurrentText()
                        }
                        // History button
                        ScanGhostButton {
                            Image(systemName: "clock.arrow.circlepath")
                                .font(.system(size: 15, weight: .medium))
                        } onTap: {
                            showingHistory = true
                        }
                        // Flash button
                        ScanGhostButton {
                            Image(systemName: cameraViewModel.isFlashOn ? "bolt.fill" : "bolt")
                                .font(.system(size: 15, weight: .medium))
                        } onTap: {
                            cameraViewModel.toggleFlash()
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 56)
                    Spacer()
                }

                // ── Bottom sheet ────────────────────────────────────────
                BottomSheet(
                    results: recognizedCharacters,
                    pickedResult: pickedResult,
                    speechSynthesizer: speechSynthesizer,
                    onPick: { pickedCharacter = $0.character.character },
                    onOpenDetail: { selectedCharacter = $0 }
                )
            }
        }
        .ignoresSafeArea()
        .onAppear {
            cameraViewModel.startSession()
            cameraViewModel.onTextRecognized = { results in
                recognizedCharacters = results
                if pickedCharacter != nil,
                   !results.contains(where: { $0.character.character == pickedCharacter }) {
                    pickedCharacter = nil
                }
            }
        }
        .onDisappear { cameraViewModel.stopSession() }
        .sheet(item: $selectedCharacter) { character in
            NavigationView {
                CharacterDetailView(character: character, speechSynthesizer: speechSynthesizer)
            }
            .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(isPresented: $showingHistory) {
            ScanHistoryView()
                .presentationBackground(CJColors.paperDynamic)
        }
        .sheet(isPresented: $showingAnalysis) {
            VisualAnalysisView(analysisText: analysisText, detectedText: recognizedCharacters.map(\.character.character).joined())
                .presentationBackground(CJColors.paperDynamic)
        }
    }

    private func analyzeCurrentText() {
        guard !recognizedCharacters.isEmpty else { return }
        guard DeepSeekService.shared.hasAPIKey else { return }

        let text = recognizedCharacters.map(\.character.character).joined()
        isAnalyzing = true

        let messages = [
            DeepSeekMessage(role: "system", content: """
                You are Cāng Jié (仓颉), an expert in Chinese language and culture. \
                The user has pointed their camera at some Chinese text. Analyze it clearly and concisely. \
                For each character or word, explain: the meaning, its role in the sentence, and any interesting cultural/historical notes. \
                Keep it educational and engaging. Respond in English with Chinese characters shown inline.
                """),
            DeepSeekMessage(role: "user", content: "Please analyze this Chinese text I photographed: \(text)")
        ]

        DeepSeekService.shared.chat(messages: messages) { result in
            DispatchQueue.main.async {
                isAnalyzing = false
                switch result {
                case .success(let reply):
                    analysisText = reply
                    showingAnalysis = true
                case .failure:
                    analysisText = "Analysis failed. Please check your DeepSeek API key in Settings."
                    showingAnalysis = true
                }
            }
        }
    }
}

// MARK: - Viewfinder corner brackets

private struct ViewfinderCorners: View {
    var body: some View {
        GeometryReader { geo in
            let len: CGFloat = 24
            let thick: CGFloat = 2
            let c = Color.white.opacity(0.85)
            ZStack {
                // TL
                CornerBracket(len: len, thick: thick, color: c)
                    .position(x: 0, y: 0)
                // TR
                CornerBracket(len: len, thick: thick, color: c)
                    .rotationEffect(.degrees(90))
                    .position(x: geo.size.width, y: 0)
                // BR
                CornerBracket(len: len, thick: thick, color: c)
                    .rotationEffect(.degrees(180))
                    .position(x: geo.size.width, y: geo.size.height)
                // BL
                CornerBracket(len: len, thick: thick, color: c)
                    .rotationEffect(.degrees(270))
                    .position(x: 0, y: geo.size.height)
            }
        }
    }
}

private struct CornerBracket: View {
    let len: CGFloat
    let thick: CGFloat
    let color: Color

    var body: some View {
        Canvas { ctx, _ in
            var p = Path()
            p.move(to: CGPoint(x: len, y: 0))
            p.addLine(to: CGPoint(x: 0, y: 0))
            p.addLine(to: CGPoint(x: 0, y: len))
            ctx.stroke(p, with: .color(color), style: StrokeStyle(lineWidth: thick, lineCap: .square))
        }
        .frame(width: len, height: len)
    }
}

// MARK: - Detection overlay (single view, all boxes in one coordinate space)

private struct DetectionOverlay: View {
    let results: [RecognitionResult]
    let frameSize: CGSize
    let previewView: PreviewUIView?
    let pickedCharacter: String?
    let onTap: (RecognitionResult) -> Void

    private func box(for result: RecognitionResult) -> CGRect {
        // Use previewLayer coordinate conversion when available — correctly handles
        // aspect-fill cropping between camera buffer and screen coordinates.
        if let pv = previewView {
            return pv.screenRect(for: result.boundingBox)
        }
        // Fallback: manual mapping (may be misaligned with aspect-fill)
        let b = result.boundingBox
        return CGRect(
            x: b.minX * frameSize.width,
            y: (1 - b.maxY) * frameSize.height,
            width: b.width * frameSize.width,
            height: b.height * frameSize.height
        )
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.clear  // anchors coordinate space to top-left

            ForEach(results) { result in
                let isPicked = result.character.character == pickedCharacter
                let b = box(for: result)
                let accent = isPicked ? Color(hex: "#E5604E") : Color.white.opacity(0.7)

                // Bounding box
                ZStack {
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.white.opacity(isPicked ? 0.15 : 0.08))
                    RoundedRectangle(cornerRadius: 6)
                        .strokeBorder(accent, lineWidth: isPicked ? 1.5 : 1)
                    Text(result.character.character)
                        .font(.system(size: min(b.width, b.height) * 0.65, weight: .light))
                        .foregroundColor(Color.white.opacity(isPicked ? 0.95 : 0.75))
                        .minimumScaleFactor(0.3)
                        .lineLimit(1)
                }
                .frame(width: b.width, height: b.height)
                .position(x: b.midX, y: b.midY)
                .onTapGesture { onTap(result) }

                // Pinyin label above the box
                VStack(spacing: 2) {
                    Text(result.character.pinyin)
                        .font(Font.custom("Georgia", size: 11).italic())
                        .foregroundColor(Color(hex: "#F4EEDF"))
                    if isPicked {
                        Text(result.character.meaning.components(separatedBy: ";").first ?? "")
                            .font(.system(size: 9))
                            .foregroundColor(Color(hex: "#E5DCC6").opacity(0.85))
                            .lineLimit(1)
                    }
                }
                .padding(.horizontal, 8).padding(.vertical, 4)
                .background(isPicked ? Color(hex: "#E5604E") : Color(hex: "#14100A").opacity(0.80))
                .clipShape(RoundedRectangle(cornerRadius: 4))
                .overlay(RoundedRectangle(cornerRadius: 4)
                    .strokeBorder(Color.white.opacity(0.12), lineWidth: 0.5))
                .fixedSize()
                .position(x: b.midX, y: b.minY - 16)
                .allowsHitTesting(false)
            }
        }
    }
}

// MARK: - Bottom sheet

private struct BottomSheet: View {
    let results: [RecognitionResult]
    let pickedResult: RecognitionResult?
    let speechSynthesizer: ChineseSpeechSynthesizer
    let onPick: (RecognitionResult) -> Void
    let onOpenDetail: (ChineseCharacter) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Handle
            RoundedRectangle(cornerRadius: 2)
                .fill(Color(hex: "#3C3228").opacity(0.3))
                .frame(width: 36, height: 4)
                .padding(.top, 14)
                .padding(.bottom, 14)

            if let picked = pickedResult {
                // Detail result
                PickedCharacterView(
                    result: picked,
                    speechSynthesizer: speechSynthesizer,
                    onOpenDetail: onOpenDetail
                )
                .padding(.horizontal, 22)
                .padding(.bottom, 32)
            } else {
                // Tap prompt + character grid
                VStack(spacing: 12) {
                    Text("DETECTED · TAP A CHARACTER ABOVE")
                        .font(.system(size: 10, weight: .regular))
                        .kerning(2.2)
                        .foregroundColor(CJColors.inkMuteDynamic)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.horizontal, 24)

                    HStack(spacing: 10) {
                        ForEach(results.prefix(4)) { result in
                            Button { onPick(result) } label: {
                                VStack(spacing: 6) {
                                    Text(result.character.character)
                                        .font(CJFont.hanLarge(40))
                                        .foregroundColor(CJColors.inkDynamic)
                                    PinyinText(text: result.character.pinyin, size: 12)
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(CJColors.paperCardDynamic)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                                )
                            }
                            .buttonStyle(PlainButtonStyle())
                        }

                        if results.isEmpty {
                            // Placeholder while no results
                            ForEach(0..<3, id: \.self) { _ in
                                RoundedRectangle(cornerRadius: 10)
                                    .fill(CJColors.paperCardDynamic)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10)
                                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                                    )
                                    .frame(height: 80)
                                    .frame(maxWidth: .infinity)
                            }
                        }
                    }
                    .padding(.horizontal, 18)

                    // Recent row
                    HStack(spacing: 10) {
                        Image(systemName: "clock.arrow.trianglehead.counterclockwise.rotate.90")
                            .font(.system(size: 13, weight: .light))
                            .foregroundColor(CJColors.inkMuteDynamic)
                        Text("Recent: 茶, 山水, 永远…")
                            .font(Font.custom("Georgia", size: 13).italic())
                            .foregroundColor(CJColors.inkMidDynamic)
                        Spacer()
                    }
                    .padding(.horizontal, 22).padding(.vertical, 12)
                    .background(CJColors.paperCardDynamic)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                    .overlay(
                        RoundedRectangle(cornerRadius: 10)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )
                    .padding(.horizontal, 18)
                }
                .padding(.bottom, 32)
            }
        }
        .background(CJColors.paperDynamic)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: .black.opacity(0.3), radius: 20, x: 0, y: -4)
    }
}

// MARK: - Picked character detail

private struct PickedCharacterView: View {
    let result: RecognitionResult
    let speechSynthesizer: ChineseSpeechSynthesizer
    let onOpenDetail: (ChineseCharacter) -> Void

    var body: some View {
        VStack(spacing: 14) {
            HStack(spacing: 16) {
                // Large hanzi
                Text(result.character.character)
                    .font(CJFont.hanLarge(64))
                    .foregroundColor(CJColors.inkDynamic)

                VStack(alignment: .leading, spacing: 4) {
                    PinyinText(text: result.character.pinyin, size: 20)
                    Text(result.character.meaning)
                        .font(Font.custom("Georgia", size: 14).italic())
                        .foregroundColor(CJColors.inkSoftDynamic)
                        .lineLimit(2)
                    HSKBadge(level: result.character.hskLevel)
                }

                Spacer()

                SpeakerButton(action: { speechSynthesizer.speak(result.character.character) }, size: 40)
            }

            HStack(spacing: 10) {
                Button { onOpenDetail(result.character) } label: {
                    Text("Open entry")
                        .font(Font.custom("Georgia", size: 14))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity).padding(.vertical, 12)
                        .background(CJColors.vermillionDynamic)
                        .clipShape(Capsule())
                }

                Button {} label: {
                    Text("Save")
                        .font(Font.custom("Georgia", size: 14))
                        .foregroundColor(CJColors.inkDynamic)
                        .padding(.horizontal, 20).padding(.vertical, 12)
                        .background(Color.clear)
                        .clipShape(Capsule())
                        .overlay(Capsule().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
                }
            }
        }
    }
}

// MARK: - Ghost button for scan overlay

private struct ScanGhostButton<Content: View>: View {
    let content: () -> Content
    var onTap: (() -> Void)? = nil

    var body: some View {
        Button(action: { onTap?() }) {
            content()
                .foregroundColor(Color(hex: "#F4EEDF"))
                .frame(width: 38, height: 38)
                .background(Color(hex: "#14100A").opacity(0.65))
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Color.white.opacity(0.1), lineWidth: 0.5))
        }
    }
}

// MARK: - Camera preview

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession
    var onLayerReady: ((PreviewUIView) -> Void)? = nil

    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.backgroundColor = .black
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        onLayerReady?(view)
        return view
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {
        onLayerReady?(uiView)
    }
}

final class PreviewUIView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }

    /// Convert a Vision normalized bounding box to screen coordinates.
    /// Vision uses bottom-left origin; AVFoundation metadata uses bottom-left too.
    func screenRect(for visionRect: CGRect) -> CGRect {
        // Vision boundingBox: origin bottom-left, values 0-1
        // Convert to AVFoundation metadata rect (same coordinate space)
        let metadataRect = CGRect(
            x: visionRect.minX,
            y: 1 - visionRect.maxY,
            width: visionRect.width,
            height: visionRect.height
        )
        return previewLayer.layerRectConverted(fromMetadataOutputRect: metadataRect)
    }
}

// MARK: - Camera view model

@MainActor
class CameraViewModel: NSObject, ObservableObject {
    private(set) var session = AVCaptureSession()
    private var videoOutput = AVCaptureVideoDataOutput()
    private var photoOutput = AVCapturePhotoOutput()
    @Published var isFlashOn = false
    @Published var isReady = false

    var onTextRecognized: (([RecognitionResult]) -> Void)?

    private let textRecognizer = TextRecognitionService()
    private var lastRecognitionTime: TimeInterval = 0
    private let recognitionInterval: TimeInterval = 0.8  // max ~1 recognition per 0.8s
    private var isRecognizing = false

    func startSession() {
        guard !session.isRunning else { return }
        Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }
            await self.setupCamera()
        }
    }

    func stopSession() { session.stopRunning() }

    func toggleFlash() {
        isFlashOn.toggle()
        guard let device = session.inputs
            .compactMap({ ($0 as? AVCaptureDeviceInput)?.device }).first,
              device.hasTorch else { return }
        try? device.lockForConfiguration()
        device.torchMode = isFlashOn ? .on : .off
        device.unlockForConfiguration()
    }

    private func setupCamera() async {
        let granted = await requestCameraPermission()
        guard granted else { return }

        session.beginConfiguration()
        session.sessionPreset = .high

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let cameraInput = try? AVCaptureDeviceInput(device: camera) else {
            session.commitConfiguration(); return
        }

        if session.canAddInput(cameraInput) { session.addInput(cameraInput) }

        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label: "VideoQueue"))
        if session.canAddOutput(videoOutput) { session.addOutput(videoOutput) }
        if session.canAddOutput(photoOutput) { session.addOutput(photoOutput) }

        session.commitConfiguration()
        session.startRunning()
        await MainActor.run { self.isReady = true }
    }

    private nonisolated func requestCameraPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            switch AVCaptureDevice.authorizationStatus(for: .video) {
            case .authorized: continuation.resume(returning: true)
            case .notDetermined:
                AVCaptureDevice.requestAccess(for: .video) { continuation.resume(returning: $0) }
            default: continuation.resume(returning: false)
            }
        }
    }
}

extension CameraViewModel: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        let now = CACurrentMediaTime()
        guard !isRecognizing, now - lastRecognitionTime >= recognitionInterval else { return }
        isRecognizing = true
        lastRecognitionTime = now
        textRecognizer.recognizeText(in: sampleBuffer) { [weak self] results in
            DispatchQueue.main.async {
                self?.onTextRecognized?(results)
                self?.isRecognizing = false
            }
        }
    }
}

extension CameraViewModel: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let imageData = photo.fileDataRepresentation(),
              let uiImage = UIImage(data: imageData) else { return }
        textRecognizer.recognizeTextInImage(uiImage) { [weak self] results in
            DispatchQueue.main.async { self?.onTextRecognized?(results) }
        }
    }
}
