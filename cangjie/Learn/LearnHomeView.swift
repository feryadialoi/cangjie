//
//  LearnHomeView.swift
//  cangjie
//

import SwiftUI

struct LearnHomeView: View {
    @EnvironmentObject var userProgress: UserProgress
    @ObservedObject private var db = LearningTopicDatabase.shared
    @State private var selectedTopic: LearningTopic?

    private var inProgressTopics: [LearningTopic] {
        db.topics.filter { topic in
            let p = userProgress.topicProgress(for: topic.slug, topicId: topic.id)
            return !p.completedLessonIds.isEmpty && p.completionRatio(topic: topic) < 1.0
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Page title — same style as Library's large title
                Text("Learn")
                    .font(.largeTitle).bold()
                    .padding(.horizontal)
                    .padding(.top, 8)

                // Continue section
                if !inProgressTopics.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Continue Learning")
                            .font(.headline).fontWeight(.semibold)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                ForEach(inProgressTopics, id: \.id) { topic in
                                    ContinueCard(topic: topic, userProgress: userProgress)
                                        .onTapGesture { selectedTopic = topic }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }
                }

                // All topics by category
                ForEach(TopicCategory.allCases, id: \.self) { category in
                    let topicsInCategory = db.topics(in: category)
                    if !topicsInCategory.isEmpty {
                        CategorySection(category: category, topics: topicsInCategory,
                                        userProgress: userProgress,
                                        onSelect: { selectedTopic = $0 })
                    }
                }
            }
            .padding(.bottom, 32)
        }
        .background(Color(UIColor.systemGroupedBackground))
        .sheet(item: $selectedTopic) { topic in
            TopicDetailView(topic: topic)
                .environmentObject(userProgress)
        }
    }
}

// MARK: - Continue card

private struct ContinueCard: View {
    let topic: LearningTopic
    let userProgress: UserProgress

    private var progress: Double {
        userProgress.topicProgress(for: topic.slug, topicId: topic.id).completionRatio(topic: topic)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(topic.emoji).font(.title)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.caption).fontWeight(.bold)
                    .foregroundColor(topic.color)
            }
            Text(topic.title)
                .font(.subheadline).fontWeight(.semibold)
                .lineLimit(1)
            ProgressView(value: progress)
                .tint(topic.color)
        }
        .padding(14)
        .frame(width: 160)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.06), radius: 6, x: 0, y: 2)
    }
}

// MARK: - Category section

private struct CategorySection: View {
    let category: TopicCategory
    let topics: [LearningTopic]
    let userProgress: UserProgress
    let onSelect: (LearningTopic) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: category.sfSymbol)
                    .foregroundColor(category.color)
                    .font(.subheadline)
                Text(category.rawValue)
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundColor(category.color)
            }
            .padding(.horizontal)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                ForEach(topics, id: \.id) { topic in
                    TopicCard(topic: topic, userProgress: userProgress)
                        .onTapGesture { onSelect(topic) }
                }
            }
            .padding(.horizontal)
        }
    }
}

// MARK: - Topic card

struct TopicCard: View {
    let topic: LearningTopic
    let userProgress: UserProgress

    private var progress: Double {
        userProgress.topicProgress(for: topic.slug, topicId: topic.id).completionRatio(topic: topic)
    }

    private var isCompleted: Bool { progress >= 1.0 }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .top) {
                Text(topic.emoji).font(.title2)
                Spacer()
                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green).font(.callout)
                } else if progress > 0 {
                    Text("\(Int(progress * 100))%")
                        .font(.caption2).fontWeight(.bold)
                        .foregroundColor(topic.color)
                }
            }

            Text(topic.title)
                .font(.subheadline).fontWeight(.semibold)
                .lineLimit(1)

            Text(topic.subtitle)
                .font(.caption2).foregroundColor(.secondary)
                .lineLimit(2)

            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.caption2).foregroundColor(.secondary)
                Text("~\(topic.estimatedMinutes) min")
                    .font(.caption2).foregroundColor(.secondary)
                Spacer()
                Text("\(topic.lessons.count) lessons")
                    .font(.caption2).foregroundColor(topic.color)
            }

            if progress > 0 {
                ProgressView(value: progress)
                    .tint(topic.color)
                    .scaleEffect(y: 0.8)
            }
        }
        .padding(14)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .shadow(color: .black.opacity(0.05), radius: 5, x: 0, y: 2)
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .strokeBorder(isCompleted ? Color.green.opacity(0.4) : Color.clear, lineWidth: 1.5)
        )
    }
}
