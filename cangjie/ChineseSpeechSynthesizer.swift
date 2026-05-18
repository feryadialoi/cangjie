//
//  ChineseSpeechSynthesizer.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import Foundation
import AVFoundation
import Combine

class ChineseSpeechSynthesizer: NSObject, ObservableObject {
    private var _synthesizer: AVSpeechSynthesizer?
    private var synthesizer: AVSpeechSynthesizer {
        if _synthesizer == nil {
            _synthesizer = AVSpeechSynthesizer()
            _synthesizer!.delegate = self
            try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try? AVAudioSession.sharedInstance().setActive(true)
        }
        return _synthesizer!
    }
    @Published var isPlaying = false
    @Published var speechRate: Float = 0.4
    @Published var voiceLanguage: String = "zh-CN"

    override init() {
        super.init()
        // synthesizer created lazily on first speak
    }
    
    // Pick the best available zh-CN voice: Premium > Enhanced > default
    private func bestChineseVoice(for language: String) -> AVSpeechSynthesisVoice? {
        let voices = AVSpeechSynthesisVoice.speechVoices()
            .filter { $0.language == language }
        // Quality: 3 = premium, 2 = enhanced, 1 = default
        if let premium = voices.first(where: { $0.quality.rawValue == 3 }) { return premium }
        if let enhanced = voices.first(where: { $0.quality.rawValue == 2 }) { return enhanced }
        return AVSpeechSynthesisVoice(language: language)
    }

    func speak(character: String, pinyin: String? = nil) {
        guard !character.isEmpty else { return }

        // Stop any current speech
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }

        // Create utterance
        let utterance = AVSpeechUtterance(string: character)
        utterance.voice = bestChineseVoice(for: voiceLanguage)
        utterance.rate = speechRate
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        // If pinyin is provided and different from character, speak both
        if let pinyin = pinyin, pinyin != character {
            let pinyinUtterance = AVSpeechUtterance(string: pinyin)
            pinyinUtterance.voice = AVSpeechSynthesisVoice(language: "en-US")
            pinyinUtterance.rate = speechRate * 0.8
            pinyinUtterance.pitchMultiplier = 0.9
            pinyinUtterance.volume = 0.8
            
            // Speak character first, then pinyin
            synthesizer.speak(utterance)
            
            // Add a small delay before speaking pinyin
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                self.synthesizer.speak(pinyinUtterance)
            }
        } else {
            synthesizer.speak(utterance)
        }
        
        isPlaying = true
    }
    
    func speak(_ text: String) {
        speak(character: text)
    }
    
    func speakPinyin(_ pinyin: String) {
        guard !pinyin.isEmpty else { return }
        
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        
        let utterance = AVSpeechUtterance(string: pinyin)
        utterance.voice = AVSpeechSynthesisVoice(language: "en-US")
        utterance.rate = speechRate
        utterance.pitchMultiplier = 1.0
        utterance.volume = 1.0
        
        synthesizer.speak(utterance)
        isPlaying = true
    }
    
    func stopSpeaking() {
        synthesizer.stopSpeaking(at: .immediate)
        isPlaying = false
    }
    
    func pauseSpeaking() {
        synthesizer.pauseSpeaking(at: .word)
    }
    
    func continueSpeaking() {
        synthesizer.continueSpeaking()
    }
    
    func setSpeechRate(_ rate: Float) {
        speechRate = max(0.1, min(1.0, rate))
    }
    
    func setVoiceLanguage(_ language: String) {
        voiceLanguage = language
    }
    
    func getAvailableVoices() -> [AVSpeechSynthesisVoice] {
        return AVSpeechSynthesisVoice.speechVoices().filter { voice in
            voice.language.hasPrefix("zh") || voice.language.hasPrefix("en")
        }
    }
}

// MARK: - AVSpeechSynthesizerDelegate
extension ChineseSpeechSynthesizer: AVSpeechSynthesizerDelegate {
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isPlaying = true
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isPlaying = false
        }
    }
    
    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        DispatchQueue.main.async {
            self.isPlaying = false
        }
    }
}