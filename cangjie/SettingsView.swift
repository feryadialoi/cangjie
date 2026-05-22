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
    @AppStorage("appLanguage") private var appLanguage: String = "en"
    @AppStorage("deepseekAPIKey") private var deepseekAPIKey: String = ""
    @AppStorage("notificationsEnabled") private var notificationsEnabled: Bool = false
    @AppStorage("notificationHour") private var notificationHour: Int = 9
    @AppStorage("notificationMinute") private var notificationMinute: Int = 0
    @State private var showingResetAlert = false
    @State private var showAPIKey = false
    @State private var notificationTime = Date()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    // Page title
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L.settingsTitle)
                            .font(Font.custom("Georgia", size: 38))
                            .foregroundColor(CJColors.inkDynamic)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)

                    // Speech section
                    sectionLabel(L.speechSection)

                    VStack(spacing: 0) {
                        // Speech rate row
                        VStack(alignment: .leading, spacing: 10) {
                            HStack {
                                Text(L.speechRate)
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
                                Label(L.testVoice, systemImage: "speaker.wave.2.fill")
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

                    // Language section
                    sectionLabel(L.languageSection)

                    VStack(spacing: 0) {
                        HStack {
                            Text(L.meaningLanguage)
                                .font(Font.custom("Georgia", size: 16))
                                .foregroundColor(CJColors.inkDynamic)
                            Spacer()
                            Picker("", selection: $appLanguage) {
                                Text(L.english).tag("en")
                                Text(L.indonesian).tag("id")
                            }
                            .pickerStyle(.segmented)
                            .frame(width: 160)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(CJColors.paperCardDynamic)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 0)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )

                    // Story Mode section
                    sectionLabel("Story Mode")

                    VStack(spacing: 0) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text("DeepSeek API Key")
                                    .font(Font.custom("Georgia", size: 16))
                                    .foregroundColor(CJColors.inkDynamic)
                                Spacer()
                                Button {
                                    showAPIKey.toggle()
                                } label: {
                                    Image(systemName: showAPIKey ? "eye.slash" : "eye")
                                        .font(.system(size: 14))
                                        .foregroundColor(CJColors.inkMuteDynamic)
                                }
                            }
                            Group {
                                if showAPIKey {
                                    TextField("sk-...", text: $deepseekAPIKey)
                                } else {
                                    SecureField("sk-...", text: $deepseekAPIKey)
                                }
                            }
                            .font(.system(size: 13, design: .monospaced))
                            .foregroundColor(CJColors.inkDynamic)
                            .padding(10)
                            .background(CJColors.paperDeepDynamic)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .overlay(RoundedRectangle(cornerRadius: 8)
                                .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))

                            Text("Get your key at platform.deepseek.com")
                                .font(.system(size: 11))
                                .foregroundColor(CJColors.inkFaintDynamic)
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(CJColors.paperCardDynamic)
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 0)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )

                    // Notifications section
                    sectionLabel("Notifications")

                    VStack(spacing: 0) {
                        // Enable toggle
                        HStack {
                            Text("Daily Reminders")
                                .font(Font.custom("Georgia", size: 16))
                                .foregroundColor(CJColors.inkDynamic)
                            Spacer()
                            Toggle("", isOn: $notificationsEnabled)
                                .tint(CJColors.vermillionDynamic)
                                .onChange(of: notificationsEnabled) { enabled in
                                    if enabled {
                                        NotificationService.shared.requestPermission { granted in
                                            if !granted { notificationsEnabled = false }
                                            else { scheduleNotifications() }
                                        }
                                    } else {
                                        NotificationService.shared.cancelAll()
                                    }
                                }
                        }
                        .padding(.horizontal, 16)
                        .padding(.vertical, 14)
                        .background(CJColors.paperCardDynamic)

                        if notificationsEnabled {
                            HairlineRule().padding(.leading, 16)
                            HStack {
                                Text("Reminder Time")
                                    .font(Font.custom("Georgia", size: 16))
                                    .foregroundColor(CJColors.inkDynamic)
                                Spacer()
                                DatePicker("", selection: $notificationTime, displayedComponents: .hourAndMinute)
                                    .labelsHidden()
                                    .onChange(of: notificationTime) { _ in
                                        let cal = Calendar.current
                                        notificationHour = cal.component(.hour, from: notificationTime)
                                        notificationMinute = cal.component(.minute, from: notificationTime)
                                        scheduleNotifications()
                                    }
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(CJColors.paperCardDynamic)
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 0)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )

                    // Learning section
                    sectionLabel(L.learningSection)

                    VStack(spacing: 0) {
                        HStack {
                            Text(L.dailyGoalSetting)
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
                    sectionLabel(L.dataSection)

                    VStack(spacing: 0) {
                        Button(role: .destructive) {
                            showingResetAlert = true
                        } label: {
                            HStack {
                                Image(systemName: "arrow.counterclockwise")
                                    .foregroundColor(CJColors.vermillionDynamic)
                                Text(L.resetProgress)
                                    .font(Font.custom("Georgia", size: 16))
                                    .foregroundColor(CJColors.vermillionDynamic)
                                Spacer()
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 14)
                            .background(CJColors.paperCardDynamic)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .alert(L.resetAlert, isPresented: $showingResetAlert) {
                            Button(L.cancel, role: .cancel) { }
                            Button("Reset", role: .destructive) {
                                let domain = Bundle.main.bundleIdentifier!
                                UserDefaults.standard.removePersistentDomain(forName: domain)
                                SRSStore.shared.reset()
                            }
                        } message: {
                            Text(L.resetMsg)
                        }
                    }
                    .overlay(
                        RoundedRectangle(cornerRadius: 0)
                            .strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5)
                    )

                    // About section
                    sectionLabel(L.aboutSection)

                    VStack(spacing: 0) {
                        HStack {
                            Text(L.version)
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
                    Button(L.done) { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
            .onAppear {
                speechSynthesizer.setSpeechRate(Float(speechRate))
                // Restore saved notification time to DatePicker
                var comps = DateComponents()
                comps.hour = notificationHour
                comps.minute = notificationMinute
                if let date = Calendar.current.date(from: comps) {
                    notificationTime = date
                }
            }
        }
    }

    private func scheduleNotifications() {
        let db = ChineseCharacterDatabase.shared
        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 1
        let char = db.characters.isEmpty ? nil : db.characters[day % db.characters.count]
        NotificationService.shared.scheduleAll(
            hour: notificationHour,
            minute: notificationMinute,
            character: char?.character ?? "学",
            pinyin: char?.pinyin ?? "xué"
        )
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
