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

    var body: some View {
        TabView(selection: $selectedTab) {
            // Camera Recognition Tab — only loaded when selected
            Group {
                if selectedTab == 0 {
                    CameraRecognitionView()
                } else {
                    Color.clear
                }
            }
            .tabItem {
                Image(systemName: "camera.viewfinder")
                Text("Scan")
            }
            .tag(0)

            // Character Library Tab
            CharacterLibraryView()
                .environmentObject(userProgress)
                .tabItem {
                    Image(systemName: "books.vertical")
                    Text("Library")
                }
                .tag(1)

            // Learn Tab
            LearnHomeView()
                .environmentObject(userProgress)
                .tabItem {
                    Image(systemName: "graduationcap.fill")
                    Text("Learn")
                }
                .tag(2)

            // Handwriting Practice Tab
            HandwritingView()
                .tabItem {
                    Image(systemName: "pencil.and.scribble")
                    Text("Write")
                }
                .tag(3)

            // Progress Tab
            LearningProgressView()
                .environmentObject(userProgress)
                .tabItem {
                    Image(systemName: "chart.line.uptrend.xyaxis")
                    Text("Progress")
                }
                .tag(4)
        }
        .accentColor(.blue)
        .onAppear {
            setupAppAppearance()
            // Start on Library tab so camera doesn't block launch
            selectedTab = 1
        }
    }
    
    private func setupAppAppearance() {
        // Configure tab bar appearance
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        
        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
        
        // Configure navigation bar appearance
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithOpaqueBackground()
        navAppearance.backgroundColor = UIColor.systemBackground
        
        UINavigationBar.appearance().standardAppearance = navAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navAppearance
        UINavigationBar.appearance().compactAppearance = navAppearance
    }
}

struct LearningProgressView: View {
    @EnvironmentObject var userProgress: UserProgress
    @ObservedObject private var database = ChineseCharacterDatabase.shared
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                Text("Your Progress")
                    .font(.largeTitle).bold()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.top, 8)

                OverallProgressCard(userProgress: userProgress, database: database)
                LearningStreakCard(userProgress: userProgress)
                DifficultyProgressSection(userProgress: userProgress, database: database)
                RecentActivitySection(userProgress: userProgress, database: database)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
        .background(Color(UIColor.systemGroupedBackground))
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
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Overall Progress")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("\(userProgress.masteredCharacters.count) of \(database.characters.count) characters")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                CircularProgressView(progress: progressPercentage)
                    .frame(width: 60, height: 60)
            }
            
            ProgressView(value: progressPercentage)
                .progressViewStyle(LinearProgressViewStyle(tint: .blue))
                .scaleEffect(y: 2.0)
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(radius: 4)
        )
    }
}

struct CircularProgressView: View {
    let progress: Double
    
    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.gray.opacity(0.2), lineWidth: 8)
            
            Circle()
                .trim(from: 0, to: progress)
                .stroke(
                    LinearGradient(colors: [.blue, .purple], startPoint: .topTrailing, endPoint: .bottomLeading),
                    style: StrokeStyle(lineWidth: 8, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .animation(.easeInOut(duration: 1.0), value: progress)
            
            Text("\(Int(progress * 100))%")
                .font(.caption)
                .fontWeight(.semibold)
        }
    }
}

struct LearningStreakCard: View {
    let userProgress: UserProgress
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Image(systemName: "flame.fill")
                        .foregroundColor(.orange)
                        .font(.title2)
                    
                    Text("Learning Streak")
                        .font(.headline)
                        .fontWeight(.semibold)
                }
                
                Text("\(userProgress.currentStreak) days")
                    .font(.title)
                    .fontWeight(.bold)
                    .foregroundColor(.orange)
                
                Text(streakMessage)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Streak visualization
            VStack {
                ForEach(0..<5) { day in
                    Circle()
                        .fill(day < userProgress.currentStreak ? Color.orange : Color.gray.opacity(0.3))
                        .frame(width: 12, height: 12)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.orange.opacity(0.1))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(Color.orange.opacity(0.3), lineWidth: 1)
                )
        )
    }
    
    private var streakMessage: String {
        if userProgress.currentStreak == 0 {
            return "Start learning to begin your streak!"
        } else if userProgress.currentStreak < 7 {
            return "Keep it up! You're doing great."
        } else if userProgress.currentStreak < 30 {
            return "Amazing streak! You're on fire!"
        } else {
            return "Incredible dedication! You're a master!"
        }
    }
}

struct DifficultyProgressSection: View {
    let userProgress: UserProgress
    let database: ChineseCharacterDatabase
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Progress by Difficulty")
                .font(.headline)
                .fontWeight(.semibold)
            
            ForEach(ChineseCharacter.DifficultyLevel.allCases, id: \.self) { difficulty in
                DifficultyProgressRow(
                    difficulty: difficulty,
                    userProgress: userProgress,
                    database: database
                )
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(radius: 4)
        )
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
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Circle()
                    .fill(difficulty.color)
                    .frame(width: 12, height: 12)
                
                Text(difficulty.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text("\(masteredCount)/\(difficultyCharacters.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            ProgressView(value: progress)
                .progressViewStyle(LinearProgressViewStyle(tint: difficulty.color))
                .scaleEffect(y: 1.5)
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
            Text("Recent Activity")
                .font(.headline)
                .fontWeight(.semibold)
            
            if recentSessions.isEmpty {
                EmptyStateView(
                    icon: "clock",
                    title: "No Recent Activity",
                    message: "Start practicing to see your activity here!"
                )
                .padding(.vertical)
            } else {
                ForEach(recentSessions) { session in
                    RecentActivityRow(session: session, database: database)
                }
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Color.white)
                .shadow(radius: 4)
        )
    }
}

struct RecentActivityRow: View {
    let session: PracticeSession
    let database: ChineseCharacterDatabase
    
    private var character: ChineseCharacter? {
        database.characters.first { $0.id == session.characterId }
    }
    
    var body: some View {
        HStack {
            // Character
            if let character = character {
                Text(character.character)
                    .font(.title2)
                    .frame(width: 40, height: 40)
                    .background(
                        Circle()
                            .fill(Color.blue.opacity(0.1))
                    )
            }
            
            VStack(alignment: .leading, spacing: 2) {
                if let character = character {
                    Text(character.pinyin)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                }
                
                Text(session.date, style: .relative)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(session.strokeAccuracy * 100))%")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(accuracyColor)
                
                Text("\(session.attempts) attempts")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 4)
    }
    
    private var accuracyColor: Color {
        if session.strokeAccuracy > 0.8 { return .green }
        else if session.strokeAccuracy > 0.6 { return .orange }
        else { return .red }
    }
}

struct EmptyStateView: View {
    let icon: String
    let title: String
    let message: String
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: icon)
                .font(.system(size: 40))
                .foregroundColor(.gray)
            
            Text(title)
                .font(.headline)
                .foregroundColor(.secondary)
            
            Text(message)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
    }
}

#Preview {
    ContentView()
}
