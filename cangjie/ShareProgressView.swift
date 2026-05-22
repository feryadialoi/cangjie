//
//  ShareProgressView.swift
//  cangjie
//
//  Renders a shareable progress card image using ImageRenderer.
//

import SwiftUI

// MARK: - Share card view (the image that gets rendered)

struct ProgressShareCard: View {
    let streak: Int
    let charactersMastered: Int
    let achievementsUnlocked: Int
    let todayCharacter: ChineseCharacter?
    let totalCharacters: Int

    private var dateString: String {
        let f = DateFormatter()
        f.dateFormat = "MMMM d, yyyy"
        return f.string(from: Date())
    }

    var body: some View {
        ZStack {
            // Background
            Color(red: 0.957, green: 0.933, blue: 0.875) // paper

            VStack(spacing: 0) {
                // Top — app identity
                HStack {
                    Text("仓颉")
                        .font(.system(size: 22, weight: .light))
                        .foregroundColor(Color(red: 0.722, green: 0.227, blue: 0.165))
                    Text("Cangjie")
                        .font(.custom("Georgia", size: 18))
                        .foregroundColor(Color(red: 0.106, green: 0.094, blue: 0.071))
                    Spacer()
                    Text(dateString)
                        .font(.system(size: 11))
                        .foregroundColor(Color(red: 0.545, green: 0.510, blue: 0.459))
                }
                .padding(.horizontal, 28)
                .padding(.top, 28)
                .padding(.bottom, 20)

                // Hairline
                Rectangle()
                    .fill(Color(red: 0.839, green: 0.800, blue: 0.706))
                    .frame(height: 0.5)
                    .padding(.horizontal, 28)

                // Today's character — hero
                if let char = todayCharacter {
                    HStack(spacing: 24) {
                        VStack(spacing: 4) {
                            Text(char.character)
                                .font(.system(size: 72, weight: .ultraLight))
                                .foregroundColor(Color(red: 0.106, green: 0.094, blue: 0.071))
                            Text(char.pinyin)
                                .font(.custom("Georgia", size: 16).italic())
                                .foregroundColor(Color(red: 0.722, green: 0.227, blue: 0.165))
                        }

                        Rectangle()
                            .fill(Color(red: 0.839, green: 0.800, blue: 0.706))
                            .frame(width: 0.5)
                            .padding(.vertical, 8)

                        VStack(alignment: .leading, spacing: 4) {
                            Text("Today's Character")
                                .font(.system(size: 9, weight: .semibold))
                                .kerning(1.5)
                                .foregroundColor(Color(red: 0.545, green: 0.510, blue: 0.459))
                            Text(char.meaning)
                                .font(.custom("Georgia", size: 14).italic())
                                .foregroundColor(Color(red: 0.361, green: 0.329, blue: 0.290))
                                .lineLimit(3)
                            Text("HSK \(char.hskLevel)")
                                .font(.system(size: 10, weight: .semibold))
                                .foregroundColor(Color(red: 0.722, green: 0.227, blue: 0.165))
                                .padding(.top, 4)
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 28)
                    .padding(.vertical, 20)
                } else {
                    Spacer().frame(height: 20)
                }

                // Hairline
                Rectangle()
                    .fill(Color(red: 0.839, green: 0.800, blue: 0.706))
                    .frame(height: 0.5)
                    .padding(.horizontal, 28)

                // Stats row
                HStack(spacing: 0) {
                    StatBlock(value: "\(streak)", label: "DAY STREAK", icon: "flame.fill")
                    divider
                    StatBlock(value: "\(charactersMastered)", label: "MASTERED", icon: "character")
                    divider
                    StatBlock(value: "\(achievementsUnlocked)", label: "BADGES", icon: "seal.fill")
                }
                .padding(.vertical, 20)
                .padding(.horizontal, 28)

                // Footer
                Rectangle()
                    .fill(Color(red: 0.839, green: 0.800, blue: 0.706))
                    .frame(height: 0.5)
                    .padding(.horizontal, 28)

                Text("Learning Chinese with Cangjie · cangjie.app")
                    .font(.system(size: 10))
                    .foregroundColor(Color(red: 0.710, green: 0.671, blue: 0.604))
                    .padding(.vertical, 14)
            }
        }
        .frame(width: 390, height: 520)
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    private var divider: some View {
        Rectangle()
            .fill(Color(red: 0.839, green: 0.800, blue: 0.706))
            .frame(width: 0.5)
            .padding(.vertical, 4)
    }
}

private struct StatBlock: View {
    let value: String
    let label: String
    let icon: String

    var body: some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 16, weight: .light))
                .foregroundColor(Color(red: 0.722, green: 0.227, blue: 0.165))
            Text(value)
                .font(.custom("Georgia", size: 28))
                .foregroundColor(Color(red: 0.106, green: 0.094, blue: 0.071))
            Text(label)
                .font(.system(size: 8, weight: .semibold))
                .kerning(1.2)
                .foregroundColor(Color(red: 0.545, green: 0.510, blue: 0.459))
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Share sheet helper

struct ShareProgressButton: View {
    let userProgress: UserProgress
    let database: ChineseCharacterDatabase
    @ObservedObject private var achievements = AchievementStore.shared
    @State private var isSharing = false
    @State private var shareImage: UIImage? = nil

    private var todayCharacter: ChineseCharacter? {
        guard !database.characters.isEmpty else { return nil }
        let day = Calendar.current.ordinality(of: .day, in: .era, for: Date()) ?? 1
        return database.characters[day % database.characters.count]
    }

    var body: some View {
        Button {
            renderAndShare()
        } label: {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: 14, weight: .light))
                .foregroundColor(CJColors.inkMidDynamic)
                .frame(width: 34, height: 34)
                .background(CJColors.paperCardDynamic.opacity(0.92))
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(CJColors.ruleDynamic, lineWidth: 0.5))
        }
        .sheet(isPresented: $isSharing) {
            if let img = shareImage {
                ShareSheet(items: [img])
            }
        }
    }

    private func renderAndShare() {
        let card = ProgressShareCard(
            streak: userProgress.currentStreak,
            charactersMastered: userProgress.masteredCharacters.count,
            achievementsUnlocked: achievements.unlockedCount,
            todayCharacter: todayCharacter,
            totalCharacters: database.characters.count
        )

        let renderer = ImageRenderer(content: card)
        renderer.scale = 3.0
        if let img = renderer.uiImage {
            shareImage = img
            isSharing = true
        }
    }
}

// MARK: - UIActivityViewController wrapper

struct ShareSheet: UIViewControllerRepresentable {
    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
