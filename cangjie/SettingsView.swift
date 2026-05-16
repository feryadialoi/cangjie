//
//  SettingsView.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import SwiftUI
import AVFoundation

struct SettingsView: View {
    @StateObject private var speechSynthesizer = ChineseSpeechSynthesizer()
    @AppStorage("speechRate") private var speechRate: Double = 0.5
    @AppStorage("selectedVoiceLanguage") private var selectedVoiceLanguage: String = "zh-CN"
    @AppStorage("showStrokeAnimation") private var showStrokeAnimation: Bool = true
    @AppStorage("enableHapticFeedback") private var enableHapticFeedback: Bool = true
    @AppStorage("darkModeEnabled") private var darkModeEnabled: Bool = false
    @AppStorage("handwritingTimeout") private var handwritingTimeout: Double = 2.0
    
    @State private var availableVoices: [AVSpeechSynthesisVoice] = []
    
    var body: some View {
        NavigationView {
            List {
                // Speech Settings
                Section("Speech") {
                    SpeechRateSlider(speechRate: $speechRate, speechSynthesizer: speechSynthesizer)
                    
                    VoiceSelectionPicker(
                        selectedLanguage: $selectedVoiceLanguage,
                        availableVoices: availableVoices,
                        speechSynthesizer: speechSynthesizer
                    )
                    
                    TestSpeechButton(speechSynthesizer: speechSynthesizer)
                }
                
                // Learning Settings
                Section("Learning") {
                    Toggle("Show Stroke Animation", isOn: $showStrokeAnimation)
                    
                    HandwritingTimeoutSlider(timeout: $handwritingTimeout)
                    
                    Toggle("Haptic Feedback", isOn: $enableHapticFeedback)
                }
                
                // Display Settings
                Section("Display") {
                    Toggle("Dark Mode", isOn: $darkModeEnabled)
                }
                
                // Data Management
                Section("Data") {
                    ResetProgressButton()
                    ExportProgressButton()
                    ImportProgressButton()
                }
                
                // About
                Section("About") {
                    AboutRow(title: "Version", value: "1.0.0")
                    AboutRow(title: "Build", value: "1")
                    
                    Link("Privacy Policy", destination: URL(string: "https://example.com/privacy")!)
                        .foregroundColor(.blue)
                    
                    Link("Support", destination: URL(string: "mailto:support@example.com")!)
                        .foregroundColor(.blue)
                }
            }
            .navigationTitle("Settings")
            .onAppear {
                loadAvailableVoices()
                updateSpeechSettings()
            }
            .onChange(of: speechRate) { newRate in
                speechSynthesizer.setSpeechRate(Float(newRate))
            }
            .onChange(of: selectedVoiceLanguage) { newLanguage in
                speechSynthesizer.setVoiceLanguage(newLanguage)
            }
        }
    }
    
    private func loadAvailableVoices() {
        availableVoices = speechSynthesizer.getAvailableVoices()
    }
    
    private func updateSpeechSettings() {
        speechSynthesizer.setSpeechRate(Float(speechRate))
        speechSynthesizer.setVoiceLanguage(selectedVoiceLanguage)
    }
}

struct SpeechRateSlider: View {
    @Binding var speechRate: Double
    let speechSynthesizer: ChineseSpeechSynthesizer
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Speech Rate")
                Spacer()
                Text("\(Int(speechRate * 100))%")
                    .foregroundColor(.secondary)
            }
            
            HStack {
                Image(systemName: "tortoise")
                    .foregroundColor(.secondary)
                
                Slider(value: $speechRate, in: 0.1...1.0)
                
                Image(systemName: "hare")
                    .foregroundColor(.secondary)
            }
        }
    }
}

struct VoiceSelectionPicker: View {
    @Binding var selectedLanguage: String
    let availableVoices: [AVSpeechSynthesisVoice]
    let speechSynthesizer: ChineseSpeechSynthesizer
    
    var body: some View {
        Picker("Voice", selection: $selectedLanguage) {
            ForEach(availableVoices, id: \.language) { voice in
                Text(voiceDisplayName(for: voice))
                    .tag(voice.language)
            }
        }
    }
    
    private func voiceDisplayName(for voice: AVSpeechSynthesisVoice) -> String {
        switch voice.language {
        case "zh-CN":
            return "Chinese (Simplified)"
        case "zh-TW":
            return "Chinese (Traditional)"
        case "zh-HK":
            return "Chinese (Hong Kong)"
        case "en-US":
            return "English (US)"
        default:
            return voice.language
        }
    }
}

struct TestSpeechButton: View {
    let speechSynthesizer: ChineseSpeechSynthesizer
    
    var body: some View {
        Button(action: {
            speechSynthesizer.speak("你好世界")
        }) {
            HStack {
                Image(systemName: "play.circle")
                Text("Test Speech")
            }
        }
    }
}

struct HandwritingTimeoutSlider: View {
    @Binding var timeout: Double
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Recognition Timeout")
                Spacer()
                Text("\(timeout, specifier: "%.1f")s")
                    .foregroundColor(.secondary)
            }
            
            Slider(value: $timeout, in: 0.5...5.0, step: 0.5)
        }
    }
}

struct ResetProgressButton: View {
    @State private var showingResetAlert = false
    
    var body: some View {
        Button(action: {
            showingResetAlert = true
        }) {
            HStack {
                Image(systemName: "arrow.counterclockwise")
                    .foregroundColor(.red)
                Text("Reset Progress")
                    .foregroundColor(.red)
            }
        }
        .alert("Reset Progress", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Reset", role: .destructive) {
                resetUserProgress()
            }
        } message: {
            Text("This will permanently delete all your learning progress. This action cannot be undone.")
        }
    }
    
    private func resetUserProgress() {
        // Reset user progress
        UserDefaults.standard.removeObject(forKey: "userProgress")
        
        // You could also reset the UserProgress object if you have access to it
        // userProgress.masteredCharacters.removeAll()
        // userProgress.practiceSessions.removeAll()
        // userProgress.currentStreak = 0
        // userProgress.totalCharactersLearned = 0
    }
}

struct ExportProgressButton: View {
    @State private var showingExportSheet = false
    
    var body: some View {
        Button(action: {
            showingExportSheet = true
        }) {
            HStack {
                Image(systemName: "square.and.arrow.up")
                Text("Export Progress")
            }
        }
        .sheet(isPresented: $showingExportSheet) {
            ExportProgressView()
        }
    }
}

struct ImportProgressButton: View {
    @State private var showingImportSheet = false
    
    var body: some View {
        Button(action: {
            showingImportSheet = true
        }) {
            HStack {
                Image(systemName: "square.and.arrow.down")
                Text("Import Progress")
            }
        }
        .sheet(isPresented: $showingImportSheet) {
            ImportProgressView()
        }
    }
}

struct AboutRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Text(value)
                .foregroundColor(.secondary)
        }
    }
}

struct ExportProgressView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var exportStatus = ""
    @State private var isExporting = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "square.and.arrow.up.circle")
                    .font(.system(size: 60))
                    .foregroundColor(.blue)
                
                Text("Export Your Progress")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Export your learning progress as a backup file that you can import later or share across devices.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                
                if isExporting {
                    ProgressView("Exporting...")
                        .padding()
                }
                
                if !exportStatus.isEmpty {
                    Text(exportStatus)
                        .foregroundColor(exportStatus.contains("Success") ? .green : .red)
                        .padding()
                }
                
                Spacer()
                
                Button(action: exportProgress) {
                    Text("Export Progress")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(12)
                }
                .disabled(isExporting)
                .padding(.horizontal)
            }
            .padding()
            .navigationTitle("Export")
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
    
    private func exportProgress() {
        isExporting = true
        exportStatus = ""
        
        // Simulate export process
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
            isExporting = false
            exportStatus = "Success! Progress exported to Files app."
        }
    }
}

struct ImportProgressView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var importStatus = ""
    @State private var isImporting = false
    @State private var showingFilePicker = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Image(systemName: "square.and.arrow.down.circle")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                
                Text("Import Your Progress")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Import a previously exported progress file to restore your learning data.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
                
                if isImporting {
                    ProgressView("Importing...")
                        .padding()
                }
                
                if !importStatus.isEmpty {
                    Text(importStatus)
                        .foregroundColor(importStatus.contains("Success") ? .green : .red)
                        .padding()
                }
                
                Spacer()
                
                Button(action: {
                    showingFilePicker = true
                }) {
                    Text("Select Progress File")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.green)
                        .cornerRadius(12)
                }
                .disabled(isImporting)
                .padding(.horizontal)
            }
            .padding()
            .navigationTitle("Import")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
        .sheet(isPresented: $showingFilePicker) {
            // File picker would go here
            Text("File Picker")
        }
    }
}

#Preview {
    SettingsView()
}