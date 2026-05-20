//
//  TopicDetailView.swift
//  cangjie
//

import SwiftUI

struct TopicDetailView: View {
    let topic: LearningTopic
    @EnvironmentObject var userProgress: UserProgress
    @Environment(\.dismiss) private var dismiss
    @State private var selectedLesson: Lesson?

    private var progress: TopicProgress {
        userProgress.topicProgress(for: topic.slug, topicId: topic.id)
    }

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Topic header
                    TopicHeaderView(topic: topic, progress: progress)

                    // Lessons list
                    VStack(spacing: 12) {
                        ForEach(topic.lessons) { lesson in
                            let isUnlocked = progress.isLessonUnlocked(lesson, in: topic)
                            let isCompleted = progress.completedLessonIds.contains(lesson.id)
                            LessonRow(lesson: lesson, isUnlocked: isUnlocked,
                                      isCompleted: isCompleted)
                                .onTapGesture {
                                    if isUnlocked { selectedLesson = lesson }
                                }
                        }
                    }
                    .padding(.horizontal)
                }
                .padding(.top, 16)
                .padding(.bottom, 32)
            }
            .background(CJColors.paperDynamic)
            .navigationTitle(topic.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(CJColors.paperDynamic, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                        .foregroundColor(CJColors.inkMidDynamic)
                }
            }
        }
        .navigationViewStyle(.stack)
        .sheet(item: $selectedLesson) { lesson in
            LessonView(topic: topic, lesson: lesson)
                .environmentObject(userProgress)
                .presentationBackground(CJColors.paperDynamic)
        }
    }
}

// MARK: - Topic header

private struct TopicHeaderView: View {
    let topic: LearningTopic
    let progress: TopicProgress

    private var completionRatio: Double {
        guard !topic.lessons.isEmpty else { return 0 }
        return Double(progress.completedLessonIds.count) / Double(topic.lessons.count)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 16) {
                // Emoji in topic-colored bg circle
                SealStamp(hanzi: topic.hanzi, size: 52)

                VStack(alignment: .leading, spacing: 6) {
                    Text(topic.subtitle)
                        .font(Font.custom("Georgia", size: 13).italic())
                        .foregroundColor(CJColors.inkMidDynamic)

                    HStack(spacing: 12) {
                        Label("\(topic.lessons.count) lessons", systemImage: "book.fill")
                        Label("~\(topic.estimatedMinutes) min", systemImage: "clock.fill")
                    }
                    .font(.caption)
                    .foregroundColor(CJColors.inkMuteDynamic)

                    if completionRatio > 0 {
                        Text("\(progress.completedLessonIds.count) of \(topic.lessons.count) complete")
                            .font(.caption)
                            .foregroundColor(CJColors.inkMuteDynamic)
                    }
                }
                Spacer()
            }

            // Linear progress bar: 4pt, moss fill, paperDeep track
            if completionRatio > 0 {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(CJColors.paperDeepDynamic)
                            .frame(height: 4)
                        RoundedRectangle(cornerRadius: 2)
                            .fill(CJColors.mossDynamic)
                            .frame(width: geo.size.width * CGFloat(completionRatio), height: 4)
                            .animation(.easeInOut, value: completionRatio)
                    }
                }
                .frame(height: 4)
            }
        }
        .padding()
        .cjCard(cornerRadius: 16)
        .padding(.horizontal)
    }
}

// MARK: - Lesson row

private struct LessonRow: View {
    let lesson: Lesson
    let isUnlocked: Bool
    let isCompleted: Bool

    var body: some View {
        HStack(spacing: 14) {
            // Status icon
            ZStack {
                Circle()
                    .fill(statusBg)
                    .frame(width: 44, height: 44)
                Image(systemName: statusIcon)
                    .font(isCompleted ? .subheadline.bold() : .subheadline)
                    .foregroundColor(statusFg)
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Lesson \(lesson.order)")
                    .font(.caption)
                    .foregroundColor(CJColors.inkMuteDynamic)
                Text(lesson.title)
                    .font(Font.custom("Georgia", size: 15))
                    .foregroundColor(isUnlocked ? CJColors.inkDynamic : CJColors.inkMuteDynamic)
                Text("\(lesson.cards.count) cards")
                    .font(.caption2)
                    .foregroundColor(CJColors.inkFaintDynamic)
            }

            Spacer()

            if isUnlocked && !isCompleted {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(CJColors.inkFaintDynamic)
            }
        }
        .padding(14)
        .cjCard(cornerRadius: 12)
        .opacity(isUnlocked ? 1.0 : 0.5)
    }

    private var statusBg: Color {
        if isCompleted { return CJColors.mossDynamic.opacity(0.15) }
        if isUnlocked  { return CJColors.vermillionDynamic.opacity(0.10) }
        return CJColors.inkFaintDynamic.opacity(0.10)
    }

    private var statusIcon: String {
        if isCompleted { return "checkmark" }
        if isUnlocked  { return "play.fill" }
        return "lock.fill"
    }

    private var statusFg: Color {
        if isCompleted { return CJColors.mossDynamic }
        if isUnlocked  { return CJColors.vermillionDynamic }
        return CJColors.inkFaintDynamic
    }
}
