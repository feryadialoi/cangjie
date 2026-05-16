//
//  TextRecognitionService.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import Foundation
import Vision
import UIKit
import CoreML

class TextRecognitionService {
    private let characterDatabase = ChineseCharacterDatabase.shared
    
    func recognizeText(in sampleBuffer: CMSampleBuffer, completion: @escaping ([RecognitionResult]) -> Void) {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            completion([])
            return
        }
        
        let request = VNRecognizeTextRequest { [weak self] request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation],
                  error == nil else {
                completion([])
                return
            }
            
            self?.processTextObservations(observations, completion: completion)
        }
        
        // Configure for Chinese text recognition
        request.recognitionLanguages = ["zh-Hans", "zh-Hant"]
        request.usesLanguageCorrection = true
        request.recognitionLevel = .accurate
        
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, options: [:])
        
        DispatchQueue.global(qos: .userInitiated).async {
            try? handler.perform([request])
        }
    }
    
    func recognizeTextInImage(_ image: UIImage, completion: @escaping ([RecognitionResult]) -> Void) {
        guard let cgImage = image.cgImage else {
            completion([])
            return
        }
        
        let request = VNRecognizeTextRequest { [weak self] request, error in
            guard let observations = request.results as? [VNRecognizedTextObservation],
                  error == nil else {
                completion([])
                return
            }
            
            self?.processTextObservations(observations, completion: completion)
        }
        
        request.recognitionLanguages = ["zh-Hans", "zh-Hant"]
        request.usesLanguageCorrection = true
        request.recognitionLevel = .accurate
        
        let handler = VNImageRequestHandler(cgImage: cgImage, options: [:])
        
        DispatchQueue.global(qos: .userInitiated).async {
            try? handler.perform([request])
        }
    }
    
    private func processTextObservations(_ observations: [VNRecognizedTextObservation], completion: @escaping ([RecognitionResult]) -> Void) {
        var results: [RecognitionResult] = []
        
        for observation in observations {
            guard let candidate = observation.topCandidates(1).first else { continue }
            
            let recognizedText = candidate.string
            
            // Process each character in the recognized text
            for (index, char) in recognizedText.enumerated() {
                let charString = String(char)
                
                // Skip non-Chinese characters
                guard isChineseCharacter(charString) else { continue }
                
                // Look up character in database
                if let chineseChar = characterDatabase.findCharacter(charString) {
                    // Calculate bounding box for individual character
                    let characterBox = calculateCharacterBoundingBox(
                        for: index,
                        in: recognizedText,
                        observation: observation
                    )
                    
                    let result = RecognitionResult(
                        character: chineseChar,
                        confidence: Double(candidate.confidence),
                        boundingBox: characterBox
                    )
                    
                    results.append(result)
                }
            }
        }
        
        completion(results)
    }
    
    private func isChineseCharacter(_ char: String) -> Bool {
        guard let unicodeScalar = char.unicodeScalars.first else { return false }
        let value = unicodeScalar.value
        
        // Check if character is in Chinese Unicode ranges
        return (value >= 0x4E00 && value <= 0x9FFF) || // CJK Unified Ideographs
               (value >= 0x3400 && value <= 0x4DBF) || // CJK Extension A
               (value >= 0xF900 && value <= 0xFAFF)    // CJK Compatibility Ideographs
    }
    
    private func calculateCharacterBoundingBox(for index: Int, in text: String, observation: VNRecognizedTextObservation) -> CGRect {
        // Estimate character position within the text bounding box
        let textBox = observation.boundingBox
        let characterWidth = textBox.width / CGFloat(text.count)
        let characterX = textBox.minX + (CGFloat(index) * characterWidth)
        
        return CGRect(
            x: characterX,
            y: textBox.minY,
            width: characterWidth,
            height: textBox.height
        )
    }
}

// MARK: - Chinese Speech Synthesizer
import AVFoundation

class ChineseSpeechSynthesizer: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    private let synthesizer = AVSpeechSynthesizer()
    @Published var isSpeaking = false
    
    override init() {
        super.init()
        synthesizer.delegate = self
    }
    
    func speak(_ text: String, rate: Float = 0.4) {
        guard !isSpeaking else { return }
        
        let utterance = AVSpeechUtterance(string: text)
        
        // Configure for Chinese
        if let chineseVoice = AVSpeechSynthesisVoice(language: "zh-CN") {
            utterance.voice = chineseVoice
        }
        
        utterance.rate = rate
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        synthesizer.speak(utterance)
    }
    
    func speakPinyin(_ pinyin: String, rate: Float = 0.4) {
        guard !isSpeaking else { return }
        
        let utterance = AVSpeechUtterance(string: pinyin)
        
        // Use English voice for pinyin pronunciation
        if let englishVoice = AVSpeechSynthesisVoice(language: "en-US") {
            utterance.voice = englishVoice
        }
        
        utterance.rate = rate * 0.8 // Slower for pinyin
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        synthesizer.speak(utterance)
    }
    
    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }
    
    func pause() {
        synthesizer.pauseSpeaking(at: .immediate)
    }
    
    func resume() {
        synthesizer.continueSpeaking()
    }
    
    // MARK: - AVSpeechSynthesizerDelegate
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = true
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isSpeaking = false
        }
    }
}