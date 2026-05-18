//
//  SettingsView.swift
//  cangjie
//

import SwiftUI
import AVFoundation

struct SettingsView: View {
    @StateObject private var speechSynthesizer = ChineseSpeechSynthesizer()
    @AppStorage("speechRate") private var speechRate: Double = 0.4
    @State private var showingResetAlert = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            List {
                Section("Speech") {
                    // Speech rate slider
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Text("Speech Rate")
                            Spacer()
                            Text("\(Int(speechRate * 100))%")
                                .foregroundColor(.secondary)
                        }
                        HStack {
                            Image(systemName: "tortoise").foregroundColor(.secondary)
                            Slider(value: $speechRate, in: 0.1...1.0)
                                .onChange(of: speechRate) { rate in
                                    speechSynthesizer.setSpeechRate(Float(rate))
                                }
                            Image(systemName: "hare").foregroundColor(.secondary)
                        }
                    }
                    .padding(.vertical, 4)

                    // Test button
                    Button {
                        speechSynthesizer.speak("你好，欢迎学习中文！")
                    } label: {
                        Label("Test Voice", systemImage: "speaker.wave.2.fill")
                    }
                }

                Section("Data") {
                    Button(role: .destructive) {
                        showingResetAlert = true
                    } label: {
                        Label("Reset All Progress", systemImage: "arrow.counterclockwise")
                    }
                    .alert("Reset Progress", isPresented: $showingResetAlert) {
                        Button("Cancel", role: .cancel) { }
                        Button("Reset", role: .destructive) {
                            // Clear all AppStorage and UserDefaults keys used by the app
                            let domain = Bundle.main.bundleIdentifier!
                            UserDefaults.standard.removePersistentDomain(forName: domain)
                        }
                    } message: {
                        Text("This will permanently delete all your learning progress. This cannot be undone.")
                    }
                }

                Section("About") {
                    HStack {
                        Text("Version")
                        Spacer()
                        Text("1.0.0").foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
            .onAppear {
                speechSynthesizer.setSpeechRate(Float(speechRate))
            }
        }
    }
}

#Preview {
    SettingsView()
}
