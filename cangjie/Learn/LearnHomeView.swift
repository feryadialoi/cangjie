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

    private var totalTopics: Int { db.topics.count }
    private var totalCategories: Int { TopicCategory.allCases.filter { !db.topics(in: $0).isEmpty }.count }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 24) {
                // Page title
                VStack(alignment: .leading, spacing: 4) {
                    Text(L.learnTitle)
                        .font(Font.custom("Georgia", size: 38))
                        .foregroundColor(CJColors.inkDynamic)
                        .padding(.horizontal)
                        .padding(.top, 8)

                    Text("\(totalTopics) topics across \(totalCategories) categories")
                        .font(Font.custom("Georgia", size: 14).italic())
                        .foregroundColor(CJColors.inkMuteDynamic)
                        .padding(.horizontal)
                }

                // Continue section
                if !inProgressTopics.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        CJSectionHeader(label: L.continueLearning, marker: "§")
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
        .background(CJColors.paperDynamic)
        .sheet(item: $selectedTopic) { topic in
            TopicDetailView(topic: topic)
                .environmentObject(userProgress)
                .presentationBackground(CJColors.paperDynamic)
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
                SealStamp(hanzi: topic.hanzi, size: 40)
                Spacer()
                Text("\(Int(progress * 100))%")
                    .font(.caption).fontWeight(.bold)
                    .foregroundColor(CJColors.vermillionDynamic)
            }
            Text(topic.title)
                .font(Font.custom("Georgia", size: 15))
                .foregroundColor(CJColors.inkDynamic)
                .lineLimit(1)

            // Progress bar: 4pt height, moss fill, paperDeep track
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 2)
                        .fill(CJColors.paperDeepDynamic)
                        .frame(height: 4)
                    RoundedRectangle(cornerRadius: 2)
                        .fill(CJColors.mossDynamic)
                        .frame(width: geo.size.width * CGFloat(progress), height: 4)
                }
            }
            .frame(height: 4)
        }
        .padding(14)
        .frame(width: 160)
        .cjCard(cornerRadius: 14)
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
            CJSectionHeader(label: category.rawValue, marker: "§")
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
                SealStamp(hanzi: topic.hanzi, size: 40)
                Spacer()
                if isCompleted {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(CJColors.mossDynamic).font(.callout)
                } else if progress > 0 {
                    Text("\(Int(progress * 100))%")
                        .font(.caption2).fontWeight(.bold)
                        .foregroundColor(CJColors.vermillionDynamic)
                }
            }

            Text(topic.title)
                .font(Font.custom("Georgia", size: 14))
                .foregroundColor(CJColors.inkDynamic)
                .lineLimit(1)

            Text(topic.subtitle)
                .font(.caption2)
                .foregroundColor(CJColors.inkMuteDynamic)
                .lineLimit(2)

            HStack(spacing: 4) {
                Image(systemName: "clock")
                    .font(.caption2).foregroundColor(CJColors.inkFaintDynamic)
                Text("~\(topic.estimatedMinutes) min")
                    .font(.caption2).foregroundColor(CJColors.inkFaintDynamic)
                Spacer()
                Text("\(topic.lessons.count) lessons")
                    .font(.caption2).foregroundColor(CJColors.inkMidDynamic)
            }

            if progress > 0 {
                // Progress bar: 4pt height, moss fill, paperDeep track
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(CJColors.paperDeepDynamic)
                            .frame(height: 4)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(CJColors.mossDynamic)
                            .frame(width: geo.size.width * CGFloat(progress), height: 4)
                    }
                }
                .frame(height: 4)
            }
        }
        .padding(14)
        .cjCard(cornerRadius: 14)
    }
}
