//
//  ContentView.swift
//  cangjie
//
//  Created by Feryadi on 17/05/26.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var userProgress = UserProgress()
    @State private var selectedTab = 0
    @State private var showingScan = false
    @State private var showingWiki = false
    @State private var showingSettings = false
    @State private var showingRadicals = false
    @State private var widgetCharacter: ChineseCharacter? = nil
    @StateObject private var widgetSpeech = ChineseSpeechSynthesizer()

    // Rendered tab icons from Claude Design SVG paths
    @State private var tabIcons: [UIImage] = []

    var body: some View {
        ZStack(alignment: .topTrailing) {
            TabView(selection: $selectedTab) {
                // Today tab
                TodayView()
                    .tabItem {
                        tabIcon(0, fallback: "sparkles")
                        Text("Today")
                    }
                    .tag(0)

                // Scan — dummy view, actual camera is fullScreenCover
                Color.clear
                    .tabItem {
                        tabIcon(1, fallback: "camera.viewfinder")
                        Text("Scan")
                    }
                    .tag(1)

                // Character Library Tab
                CharacterLibraryView()
                    .environmentObject(userProgress)
                    .tabItem {
                        tabIcon(2, fallback: "books.vertical")
                        Text("Library")
                    }
                    .tag(2)

                // Learn Tab
                LearnHomeView()
                    .environmentObject(userProgress)
                    .tabItem {
                        tabIcon(3, fallback: "graduationcap.fill")
                        Text("Learn")
                    }
                    .tag(3)

                // Progress Tab
                LearningProgressView()
                    .environmentObject(userProgress)
                    .tabItem {
                        tabIcon(4, fallback: "chart.line.uptrend.xyaxis")
                        Text("Progress")
                    }
                    .tag(4)
            }
            .accentColor(Color(hex: "#B83A2A"))
            .onAppear { renderTabIcons() }
            .onChange(of: selectedTab) { tab in
                if tab == 1 {
                    selectedTab = 0  // snap back first so tab bar isn't left on Scan
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                        showingScan = true
                    }
                }
            }

            // Shared accessory buttons — Radicals + Wiki + Settings
            HStack(spacing: 4) {
                AccessoryButton(icon: "character.book.closed") { showingRadicals = true }
                AccessoryButton(icon: "book.pages") { showingWiki = true }
                AccessoryButton(icon: "gearshape") { showingSettings = true }
            }
            .padding(.trailing, 16)
            .padding(.top, 16)
        }
        .onAppear { setupAppAppearance() }
        .onOpenURL { url in
            // cangjie://daily-hanzi/<character>
            guard url.scheme == "cangjie",
                  url.host == "daily-hanzi",
                  let char = url.pathComponents.dropFirst().first,
                  let decoded = char.removingPercentEncoding
            else { return }
            selectedTab = 0  // switch to Today tab
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                widgetCharacter = ChineseCharacterDatabase.shared.findCharacter(decoded)
            }
        }
        .sheet(item: $widgetCharacter) { char in
            NavigationView {
                CharacterDetailView(character: char, speechSynthesizer: widgetSpeech)
            }
            .presentationBackground(CJColors.paperDynamic)
        }
        .fullScreenCover(isPresented: $showingScan) {
            CameraRecognitionView()
                .background(Color.black)
        }
        .sheet(isPresented: $showingRadicals) { RadicalBrowserView().presentationBackground(CJColors.paperDynamic) }
        .sheet(isPresented: $showingWiki) { WikiView().presentationBackground(CJColors.paperDynamic) }
        .sheet(isPresented: $showingSettings) { SettingsView().presentationBackground(CJColors.paperDynamic) }
    }

    @ViewBuilder
    private func tabIcon(_ index: Int, fallback: String) -> some View {
        if index < tabIcons.count {
            Image(uiImage: tabIcons[index]).renderingMode(.template)
        } else {
            Image(systemName: fallback)
        }
    }

    private func renderTabIcons() {
        guard tabIcons.isEmpty else { return }
        let views: [AnyView] = [
            AnyView(CJTabIcon { CJIconToday() }),
            AnyView(CJTabIcon { CJIconScan() }),
            AnyView(CJTabIcon { CJIconLibrary() }),
            AnyView(CJTabIcon { CJIconLearn() }),
            AnyView(CJTabIcon { CJIconProgress() }),
        ]
        tabIcons = views.compactMap { view in
            let renderer = ImageRenderer(content: view)
            renderer.scale = UIScreen.main.scale
            return renderer.uiImage
        }
    }

    private func setupAppAppearance() {
        // Tab bar — paper edge background, hairline top border
        let tabBg = UIColor(hex: "#E1D7BD")
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = tabBg

        // Selected: ink color; unselected: inkMute
        let inkColor = UIColor(hex: "#1B1812")
        let mutedColor = UIColor(hex: "#8B8275")
        let vermColor = UIColor(hex: "#B83A2A")

        let normalAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9, weight: .regular),
            .kern: 1.5
        ]
        let selectedAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 9, weight: .semibold),
            .kern: 1.5
        ]

        appearance.stackedLayoutAppearance.normal.iconColor = mutedColor
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttrs.merging(
            [.foregroundColor: mutedColor], uniquingKeysWith: { $1 })
        appearance.stackedLayoutAppearance.selected.iconColor = inkColor
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttrs.merging(
            [.foregroundColor: inkColor], uniquingKeysWith: { $1 })

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance

        // Navigation bar — paper background
        let paperBg = UIColor(hex: "#F4EEDF")
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = paperBg
        navAppearance.titleTextAttributes = [
            .foregroundColor: inkColor,
            .font: UIFont(name: "Georgia", size: 17) ?? UIFont.systemFont(ofSize: 17)
        ]
        navAppearance.buttonAppearance.normal.titleTextAttributes = [
            .foregroundColor: vermColor
        ]

        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
        UINavigationBar.appearance().tintColor = vermColor
    }
}

// Shared accessory button — paperCard ghost circle, inkMid icon
private struct AccessoryButton: View {
    let icon: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .light))
                .foregroundColor(CJColors.inkMidDynamic)
                .frame(width: 34, height: 34)
                .background(CJColors.paperCardDynamic.opacity(0.92))
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
        }
    }
}

struct LearningProgressView: View {
    @EnvironmentObject var userProgress: UserProgress
    @ObservedObject private var database = ChineseCharacterDatabase.shared

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Title
                VStack(alignment: .leading, spacing: 4) {
                    Text("Progress")
                        .font(Font.custom("Georgia", size: 38))
                        .kerning(-0.5)
                        .foregroundColor(CJColors.inkDynamic)
                    Text("Your learning journey")
                        .font(Font.custom("Georgia", size: 13).italic())
                        .foregroundColor(CJColors.inkMuteDynamic)
                }
                .padding(.top, 16)

                OverallProgressCard(userProgress: userProgress, database: database)
                LearningStreakCard(userProgress: userProgress)
                DifficultyProgressSection(userProgress: userProgress, database: database)
                RecentActivitySection(userProgress: userProgress, database: database)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(CJColors.paperDynamic.ignoresSafeArea())
    }
}

struct OverallProgressCard: View {
    let userProgress: UserProgress
    let database: ChineseCharacterDatabase

    private var progressPercentage: Double {
        guard !database.characters.isEmpty else { return 0.0 }
        return Double(userProgress.masteredCharacters.count) / Double(database.characters.count)
    }

    var body: some View {
        VStack(spacing: 16) {
            // Stats row
            HStack(spacing: 0) {
                ProgressStatCell(
                    label: "LEARNED",
                    value: "\(userProgress.masteredCharacters.count)"
                )
                Rectangle().fill(CJColors.ruleDynamic).frame(width: 0.5).padding(.vertical, 8)
                ProgressStatCell(
                    label: "TOTAL",
                    value: "\(database.characters.count)"
                )
                Rectangle().fill(CJColors.ruleDynamic).frame(width: 0.5).padding(.vertical, 8)
                ProgressStatCell(
                    label: "COMPLETE",
                    value: "\(Int(progressPercentage * 100))%"
                )
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(CJColors.paperDeepDynamic)
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(CJColors.mossDynamic)
                        .frame(width: geo.size.width * progressPercentage, height: 4)
                }
            }
            .frame(height: 4)
        }
        .padding(16)
        .cjCard(cornerRadius: 14)
    }
}

private struct ProgressStatCell: View {
    let label: String
    let value: String

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 8, weight: .semibold))
                .kerning(1.2)
                .foregroundColor(CJColors.inkMuteDynamic)
            Text(value)
                .font(Font.custom("Georgia", size: 36))
                .foregroundColor(CJColors.inkDynamic)
        }
        .frame(maxWidth: .infinity)
    }
}

// CircularProgressView kept for any potential future reuse but no longer used in main flow
struct CircularProgressView: View {
    let progress: Double

    var body: some View {
        ZStack {
            Circle()
                .stroke(CJColors.paperDeepDynamic, lineWidth: 6)
            Circle()
                .trim(from: 0, to: progress)
                .stroke(CJColors.mossDynamic,
                        style: StrokeStyle(lineWidth: 6, lineCap: .round))
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1.0), value: progress)
            Text("\(Int(progress * 100))%")
                .font(.system(size: 10, weight: .semibold))
                .foregroundColor(CJColors.inkDynamic)
        }
    }
}

struct LearningStreakCard: View {
    let userProgress: UserProgress

    var body: some View {
        HStack(spacing: 0) {
            ProgressStatCell(label: "STREAK", value: "\(userProgress.currentStreak)")
            Rectangle().fill(CJColors.ruleDynamic).frame(width: 0.5).padding(.vertical, 8)
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 6) {
                    Image(systemName: "flame.fill")
                        .foregroundColor(Color(hex: "#B83A2A"))
                        .font(.system(size: 14))
                    Text("DAYS")
                        .font(.system(size: 8, weight: .semibold))
                        .kerning(1.2)
                        .foregroundColor(CJColors.inkMuteDynamic)
                }
                Text(streakMessage)
                    .font(Font.custom("Georgia", size: 13).italic())
                    .foregroundColor(CJColors.inkMidDynamic)
                    .lineLimit(2)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.leading, 16)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(16)
        .cjCard(cornerRadius: 14)
    }

    private var streakMessage: String {
        if userProgress.currentStreak == 0 {
            return "Start learning to begin your streak!"
        } else if userProgress.currentStreak < 7 {
            return "Keep it up! You're doing great."
        } else if userProgress.currentStreak < 30 {
            return "Amazing streak! You're on fire!"
        } else {
            return "Incredible dedication!"
        }
    }
}

struct DifficultyProgressSection: View {
    let userProgress: UserProgress
    let database: ChineseCharacterDatabase

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            CJSectionHeader(label: "Progress by Difficulty", marker: "§")
            ForEach(ChineseCharacter.DifficultyLevel.allCases, id: \.self) { difficulty in
                DifficultyProgressRow(
                    difficulty: difficulty,
                    userProgress: userProgress,
                    database: database
                )
            }
        }
        .padding(16)
        .cjCard(cornerRadius: 14)
    }
}

struct DifficultyProgressRow: View {
    let difficulty: ChineseCharacter.DifficultyLevel
    let userProgress: UserProgress
    let database: ChineseCharacterDatabase

    private var difficultyCharacters: [ChineseCharacter] {
        database.getCharactersByDifficulty(difficulty)
    }

    private var masteredCount: Int {
        difficultyCharacters.filter { userProgress.masteredCharacters.contains($0.id) }.count
    }

    private var progress: Double {
        guard !difficultyCharacters.isEmpty else { return 0.0 }
        return Double(masteredCount) / Double(difficultyCharacters.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(difficulty.rawValue.uppercased())
                    .font(.system(size: 10, weight: .semibold))
                    .kerning(0.8)
                    .foregroundColor(CJColors.inkMidDynamic)
                Spacer()
                Text("\(masteredCount)/\(difficultyCharacters.count)")
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(CJColors.inkMuteDynamic)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(CJColors.paperDeepDynamic)
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(difficulty.color.opacity(0.8))
                        .frame(width: geo.size.width * progress, height: 4)
                }
            }
            .frame(height: 4)
        }
    }
}

struct RecentActivitySection: View {
    let userProgress: UserProgress
    let database: ChineseCharacterDatabase

    private var recentSessions: [PracticeSession] {
        Array(userProgress.practiceSessions.suffix(5).reversed())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            CJSectionHeader(label: "Recent Activity", marker: "§")

            if recentSessions.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "No Recent Activity",
                    message: "Start practicing to see your activity here!"
                )
                .padding(.vertical)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(recentSessions.enumerated()), id: \.element.id) { index, session in
                        RecentActivityRow(session: session, database: database)
                        if index < recentSessions.count - 1 {
                            HairlineRule()
                                .padding(.leading, 52)
                        }
                    }
                }
            }
        }
        .padding(16)
        .cjCard(cornerRadius: 14)
    }
}

struct RecentActivityRow: View {
    let session: PracticeSession
    let database: ChineseCharacterDatabase

    private var character: ChineseCharacter? {
        database.characters.first { $0.id == session.characterId }
    }

    var body: some View {
        HStack(spacing: 12) {
            if let character = character {
                Text(character.character)
                    .font(CJFont.hanLarge(26))
                    .foregroundColor(CJColors.inkDynamic)
                    .frame(width: 40, alignment: .center)
            }

            VStack(alignment: .leading, spacing: 2) {
                if let character = character {
                    PinyinText(text: character.pinyin, size: 13)
                }
                Text(session.date, style: .relative)
                    .font(.system(size: 11))
                    .foregroundColor(CJColors.inkMuteDynamic)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(session.strokeAccuracy * 100))%")
                    .font(Font.custom("Georgia", size: 16))
                    .foregroundColor(accuracyColor)
                Text("\(session.attempts) attempts")
                    .font(.system(size: 10))
                    .foregroundColor(CJColors.inkFaintDynamic)
            }
        }
        .padding(.vertical, 10)
    }

    private var accuracyColor: Color {
        if session.strokeAccuracy > 0.8 { return CJColors.mossDynamic }
        else if session.strokeAccuracy > 0.6 { return Color(hex: "#9A6A1F") }
        else { return CJColors.vermillionDynamic }
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String

    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 32))
                .foregroundColor(CJColors.inkFaintDynamic)
            Text(title)
                .font(Font.custom("Georgia", size: 15).weight(.medium))
                .foregroundColor(CJColors.inkMuteDynamic)
            Text(message)
                .font(Font.custom("Georgia", size: 13).italic())
                .foregroundColor(CJColors.inkFaintDynamic)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ContentView()
}
