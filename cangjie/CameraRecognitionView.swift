//
//  CameraRecognitionView.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import SwiftUI
import VisionKit
import Vision
import AVFoundation
import Combine

struct CameraRecognitionView: View {
    @StateObject private var cameraViewModel = CameraViewModel()
    @StateObject private var speechSynthesizer = ChineseSpeechSynthesizer()
    @State private var recognizedCharacters: [RecognitionResult] = []
    @State private var selectedCharacter: ChineseCharacter?
    @State private var isShowingCharacterDetail = false
    
    var body: some View {
        NavigationView {
            GeometryReader { geometry in
                ZStack {
                    // Camera View
                    CameraPreviewView(session: cameraViewModel.session)
                        .ignoresSafeArea()
                    
                    // Recognition overlay
                    ForEach(recognizedCharacters) { result in
                        RecognitionOverlay(result: result, frameSize: geometry.size)
                            .onTapGesture {
                                selectedCharacter = result.character
                                isShowingCharacterDetail = true
                                speechSynthesizer.speak(result.character.character)
                            }
                    }
                    
                    // Controls overlay
                    VStack {
                        Spacer()
                        
                        HStack {
                            // Flash toggle
                            Button(action: { cameraViewModel.toggleFlash() }) {
                                Image(systemName: cameraViewModel.isFlashOn ? "bolt.fill" : "bolt.slash.fill")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(Circle())
                            }
                            
                            Spacer()
                            
                            // Capture button
                            Button(action: { cameraViewModel.capturePhoto() }) {
                                Circle()
                                    .stroke(Color.white, lineWidth: 4)
                                    .frame(width: 70, height: 70)
                                    .overlay(
                                        Circle()
                                            .fill(Color.white)
                                            .frame(width: 60, height: 60)
                                    )
                            }
                            
                            Spacer()
                            
                            // Camera switch
                            Button(action: { cameraViewModel.switchCamera() }) {
                                Image(systemName: "camera.rotate")
                                    .font(.title2)
                                    .foregroundColor(.white)
                                    .padding()
                                    .background(Color.black.opacity(0.6))
                                    .clipShape(Circle())
                            }
                        }
                        .padding(.horizontal, 30)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationTitle("Character Recognition")
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                cameraViewModel.startSession()
                cameraViewModel.onTextRecognized = { results in
                    recognizedCharacters = results
                }
            }
            .onDisappear {
                cameraViewModel.stopSession()
            }
            .sheet(isPresented: $isShowingCharacterDetail) {
                if let character = selectedCharacter {
                    NavigationView {
                        CharacterDetailView(character: character, speechSynthesizer: speechSynthesizer)
                    }
                    .presentationBackground(Color(UIColor.systemGroupedBackground))
                }
            }
        }
    }
}

struct RecognitionOverlay: View {
    let result: RecognitionResult
    let frameSize: CGSize
    
    var body: some View {
        let adjustedBox = adjustBoundingBox(result.boundingBox, for: frameSize)
        
        RoundedRectangle(cornerRadius: 8)
            .stroke(Color.red, lineWidth: 2)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.red.opacity(0.2))
            )
            .frame(width: adjustedBox.width, height: adjustedBox.height)
            .position(x: adjustedBox.midX, y: adjustedBox.midY)
            .overlay(
                VStack {
                    Text(result.character.character)
                        .font(.title2)
                        .bold()
                        .foregroundColor(.white)
                    Text(result.character.pinyin)
                        .font(.caption)
                        .foregroundColor(.white)
                    Text(String(format: "%.0f%%", result.confidence * 100))
                        .font(.caption2)
                        .foregroundColor(.white)
                }
                .padding(4)
                .background(Color.black.opacity(0.8))
                .cornerRadius(6)
                .position(x: adjustedBox.midX, y: adjustedBox.minY - 20)
            )
    }
    
    private func adjustBoundingBox(_ box: CGRect, for size: CGSize) -> CGRect {
        // Convert Vision coordinate system to SwiftUI coordinate system
        let x = box.minX * size.width
        let y = (1 - box.maxY) * size.height
        let width = box.width * size.width
        let height = box.height * size.height
        
        return CGRect(x: x, y: y, width: width, height: height)
    }
}

struct CameraPreviewView: UIViewRepresentable {
    let session: AVCaptureSession

    func makeUIView(context: Context) -> PreviewUIView {
        let view = PreviewUIView()
        view.backgroundColor = .black
        view.previewLayer.session = session
        view.previewLayer.videoGravity = .resizeAspectFill
        return view
    }

    func updateUIView(_ uiView: PreviewUIView, context: Context) {}
}

final class PreviewUIView: UIView {
    override class var layerClass: AnyClass { AVCaptureVideoPreviewLayer.self }
    var previewLayer: AVCaptureVideoPreviewLayer { layer as! AVCaptureVideoPreviewLayer }
}

@MainActor
class CameraViewModel: NSObject, ObservableObject {
    private(set) var session = AVCaptureSession()
    private var videoOutput = AVCaptureVideoDataOutput()
    private var photoOutput = AVCapturePhotoOutput()
    @Published var isFlashOn = false
    @Published var isReady = false

    var onTextRecognized: (([RecognitionResult]) -> Void)?

    private let textRecognizer = TextRecognitionService()

    func startSession() {
        guard !session.isRunning else { return }
        Task.detached(priority: .userInitiated) { [weak self] in
            guard let self else { return }
            await self.setupCamera()
        }
    }
    
    func stopSession() {
        session.stopRunning()
    }
    
    func toggleFlash() {
        isFlashOn.toggle()
        updateFlashMode()
    }
    
    func switchCamera() {
        // Implementation for switching between front and back camera
        session.beginConfiguration()
        
        guard let currentInput = session.inputs.first as? AVCaptureDeviceInput else {
            session.commitConfiguration()
            return
        }
        
        session.removeInput(currentInput)
        
        let newDevice: AVCaptureDevice?
        if currentInput.device.position == .back {
            newDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .front)
        } else {
            newDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)
        }
        
        guard let device = newDevice,
              let newInput = try? AVCaptureDeviceInput(device: device) else {
            session.addInput(currentInput)
            session.commitConfiguration()
            return
        }
        
        session.addInput(newInput)
        session.commitConfiguration()
    }
    
    func capturePhoto() {
        let settings = AVCapturePhotoSettings()
        if isFlashOn {
            settings.flashMode = .on
        }
        photoOutput.capturePhoto(with: settings, delegate: self)
    }
    
    private func setupCamera() async {
        let granted = await requestCameraPermission()
        guard granted else { return }

        session.beginConfiguration()
        session.sessionPreset = .high

        guard let camera = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back),
              let cameraInput = try? AVCaptureDeviceInput(device: camera) else {
            session.commitConfiguration()
            return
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
            case .authorized:
                continuation.resume(returning: true)
            case .notDetermined:
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    continuation.resume(returning: granted)
                }
            default:
                continuation.resume(returning: false)
            }
        }
    }
    
    private func updateFlashMode() {
        guard let device = session.inputs.compactMap({ ($0 as? AVCaptureDeviceInput)?.device }).first,
              device.hasTorch else { return }
        
        do {
            try device.lockForConfiguration()
            device.torchMode = isFlashOn ? .on : .off
            device.unlockForConfiguration()
        } catch {
            print("Error updating flash mode: \(error)")
        }
    }
}

extension CameraViewModel: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        textRecognizer.recognizeText(in: sampleBuffer) { [weak self] results in
            DispatchQueue.main.async {
                self?.onTextRecognized?(results)
            }
        }
    }
}

extension CameraViewModel: AVCapturePhotoCaptureDelegate {
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: Error?) {
        guard let imageData = photo.fileDataRepresentation(),
              let uiImage = UIImage(data: imageData) else { return }
        
        // Process captured image for more detailed text recognition
        textRecognizer.recognizeTextInImage(uiImage) { [weak self] results in
            DispatchQueue.main.async {
                self?.onTextRecognized?(results)
            }
        }
    }
}

#Preview {
    CameraRecognitionView()
}