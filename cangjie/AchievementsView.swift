//
//  AchievementsView.swift
//  cangjie
//

import SwiftUI

// MARK: - Achievements section (embedded in Progress tab)

struct AchievementsSectionView: View {
    @ObservedObject private var store = AchievementStore.shared

    private var categories: [(String, Achievement.Category, [Achievement])] {
        [
            ("Streak", .streak, store.achievements.filter { $0.category == .streak }),
            ("Characters", .characters, store.achievements.filter { $0.category == .characters }),
            ("Writing", .writing, store.achievements.filter { $0.category == .writing }),
            ("Cards", .cards, store.achievements.filter { $0.category == .cards }),
        ]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Header
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Achievements")
                        .font(Font.custom("Georgia", size: 22))
                        .foregroundColor(CJColors.inkDynamic)
                    Text("\(store.unlockedCount) of \(store.totalCount) unlocked")
                        .font(.system(size: 12))
                        .foregroundColor(CJColors.inkMuteDynamic)
                }
                Spacer()
                // Overall progress ring
                ZStack {
                    Circle()
                        .stroke(CJColors.paperEdgeDynamic, lineWidth: 4)
                    Circle()
                        .trim(from: 0, to: CGFloat(store.unlockedCount) / CGFloat(store.totalCount))
                        .stroke(CJColors.vermillionDynamic, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                    Text("\(Int(CGFloat(store.unlockedCount) / CGFloat(store.totalCount) * 100))%")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(CJColors.vermillionDynamic)
                }
                .frame(width: 48, height: 48)
            }

            // Categories
            ForEach(categories, id: \.0) { name, _, items in
                VStack(alignment: .leading, spacing: 8) {
                    Text(name.uppercased())
                        .font(.system(size: 9, weight: .semibold))
                        .kerning(1.5)
                        .foregroundColor(CJColors.inkMuteDynamic)

                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        ForEach(items) { achievement in
                            AchievementBadge(achievement: achievement)
                        }
                    }
                }
            }
        }
        .padding(20)
        .cjCard(cornerRadius: 16)
    }
}

// MARK: - Individual badge

struct AchievementBadge: View {
    let achievement: Achievement

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                Circle()
                    .fill(achievement.isUnlocked
                          ? CJColors.vermillionDynamic.opacity(0.12)
                          : CJColors.paperDeepDynamic)
                    .frame(width: 52, height: 52)
                    .overlay(Circle().strokeBorder(
                        achievement.isUnlocked ? CJColors.vermillionDynamic.opacity(0.4) : CJColors.ruleDynamic,
                        lineWidth: 0.5))

                Image(systemName: achievement.icon)
                    .font(.system(size: 22, weight: .light))
                    .foregroundColor(achievement.isUnlocked ? CJColors.vermillionDynamic : CJColors.inkFaintDynamic)
            }

            Text(achievement.title)
                .font(.system(size: 9, weight: .medium))
                .foregroundColor(achievement.isUnlocked ? CJColors.inkDynamic : CJColors.inkFaintDynamic)
                .multilineTextAlignment(.center)
                .lineLimit(2)

            if achievement.isUnlocked, let date = achievement.unlockedAt {
                Text(date, style: .date)
                    .font(.system(size: 8))
                    .foregroundColor(CJColors.inkFaintDynamic)
            } else {
                Text(achievement.description)
                    .font(.system(size: 8))
                    .foregroundColor(CJColors.inkFaintDynamic)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
        }
        .padding(.vertical, 8)
        .padding(.horizontal, 4)
        .frame(maxWidth: .infinity)
        .opacity(achievement.isUnlocked ? 1.0 : 0.5)
    }
}

// MARK: - Toast notification

struct AchievementToast: View {
    let achievement: Achievement

    var body: some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(CJColors.vermillionDynamic.opacity(0.15))
                    .frame(width: 40, height: 40)
                Image(systemName: achievement.icon)
                    .font(.system(size: 18, weight: .light))
                    .foregroundColor(CJColors.vermillionDynamic)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Achievement Unlocked!")
                    .font(.system(size: 10, weight: .semibold))
                    .kerning(0.5)
                    .foregroundColor(CJColors.vermillionDynamic)
                Text(achievement.title)
                    .font(Font.custom("Georgia", size: 14))
                    .foregroundColor(CJColors.inkDynamic)
                Text(achievement.description)
                    .font(.system(size: 11))
                    .foregroundColor(CJColors.inkMuteDynamic)
            }

            Spacer()
        }
        .padding(14)
        .background(CJColors.paperCardDynamic)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14)
            .strokeBorder(CJColors.vermillionDynamic.opacity(0.3), lineWidth: 0.5))
        .shadow(color: CJColors.inkDynamic.opacity(0.1), radius: 12, x: 0, y: 4)
        .padding(.horizontal, 20)
    }
}
