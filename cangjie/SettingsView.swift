//
//  SettingsView.swift
//  cangjie
//

import SwiftUI
import AVFoundation

struct SettingsView: View {
    @StateObject private var speechSynthesizer = ChineseSpeechSynthesizer()
    @AppStorage("speechRate") private var speechRate: Double = 0.4
    @AppStorage("dailyGoal") private var dailyGoal: Int = 20
    @State private var showingResetAlert = false
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Page title
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Settings")
                            .font(Font.custom("Georgia", size: 38))
                            .foregroundColor(CJColors.inkDynamic)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)

                    // Speech section
                    sectionLabel("Speech")

                    VStack(spacing: 0) {
                        // Speech rate row
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text("Speech Rate")
                                    .font(Font.custom("Georgia", size: 16))
                                    .foregroundColor(CJColors.inkDynamic)
                                Spacer()
                                Text("\(Int(speechRate * 100))%")
                                    .font(.caption)
                                    .foregroundColor(CJColors.inkMuteDynamic)
                            }
                            HStack {
                                Image(systemName: "tortoise")
                                    .foregroundColor(CJColors.inkFaintDynamic)
                                Slider(value: $speechRate, in: 0.1...1.0)
                                    .tint(CJColors.vermillionDynamic)
                                    .onChange(of: speechRate) { rate in
                                        speechSynthesizer.setSpeechRate(Float(rate))
                                    }
                                Image(systemName: "hare")
                                    .foregroundColor(CJColors.inkFaintDynamic)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(CJColors.paperCardDynamic)

                        HairlineRule().padding(.leading, 16)

                        // Test voice row
                        Button {
                            speechSynthesizer.speak("你好，欢迎学习中文！")
                        } label: {
                            HStack {
                                Label("Test Voice", systemImage: "speaker.wave.2.fill")
                                    .font(Font.custom("Georgia", size: 16))
                                    .foregroundColor(CJColors.inkDynamic)
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.caption)
                                    .foregroundColor(CJColors.inkFaintDynamic)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(CJColors.paperCardDynamic)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 0)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )

                    // Learning section
                    sectionLabel("Learning")

                    VStack(spacing: 0) {
                        HStack {
                            Text("Daily Goal")
                                .font(Font.custom("Georgia", size: 16))
                                .foregroundColor(CJColors.inkDynamic)
                            Spacer()
                            Picker("", selection: $dailyGoal) {
                                Text("10").tag(10)
                                Text("20").tag(20)
                                Text("30").tag(30)
                            }
                            .pickerStyle(.segmented)
                            .frame(width: 120)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(CJColors.paperCardDynamic)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 0)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )

                    // Data section
                    sectionLabel("Data")

                    VStack(spacing: 0) {
                        Button(role: .destructive) {
                            showingResetAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                    .foregroundColor(CJColors.vermillionDynamic)
                                Text("Reset All Progress")
                                    .font(Font.custom("Georgia", size: 16))
                                    .foregroundColor(CJColors.vermillionDynamic)
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(CJColors.paperCardDynamic)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .alert("Reset Progress", isPresented: $showingResetAlert) {
                            Button("Cancel", role: .cancel) { }
                            Button("Reset", role: .destructive) {
                                let domain = Bundle.main.bundleIdentifier!
                                UserDefaults.standard.removePersistentDomain(forName: domain)
                                SRSStore.shared.reset()
                            }
                        } message: {
                            Text("This will permanently delete all your learning progress and review cards. This cannot be undone.")
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 0)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )

                    // About section
                    sectionLabel("About")

                    VStack(spacing: 0) {
                        HStack {
                            Text("Version")
                                .font(Font.custom("Georgia", size: 16))
                                .foregroundColor(CJColors.inkDynamic)
                            Spacer()
                            Text("1.0.0")
                                .font(Font.custom("Georgia", size: 16).italic())
                                .foregroundColor(CJColors.inkMuteDynamic)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(CJColors.paperCardDynamic)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 0)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )

                    Spacer().frame(height: 32)
                }
            }
            .background(CJColors.paperDynamic)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .onAppear {
                speechSynthesizer.setSpeechRate(Float(speechRate))
            }
        }
    }

    @ViewBuilder
    private func sectionLabel(_ text: String) -> some View {
        Text(text.uppercased())
            .font(.system(size: 9, weight: .semibold))
            .kerning(1.5)
            .foregroundColor(CJColors.inkMuteDynamic)
            .padding(.horizontal, 16)
            .padding(.top, 24)
            .padding(.bottom, 6)
    }
}

#Preview {
    SettingsView()
}
