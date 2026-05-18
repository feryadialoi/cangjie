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
                                      isCompleted: isCompleted, color: topic.color)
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
            .background(Color(UIColor.systemGroupedBackground))
            .navigationTitle(topic.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Done") { dismiss() }
                }
            }
        }
        .navigationViewStyle(.stack)
        .sheet(item: $selectedLesson) { lesson in
            LessonView(topic: topic, lesson: lesson)
                .environmentObject(userProgress)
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
        VStack(spacing: 16) {
            HStack(spacing: 20) {
                // Emoji + progress ring
                ZStack {
                    Circle()
                        .stroke(topic.color.opacity(0.15), lineWidth: 8)
                        .frame(width: 80, height: 80)
                    Circle()
                        .trim(from: 0, to: completionRatio)
                        .stroke(topic.color, style: StrokeStyle(lineWidth: 8, lineCap: .round))
                        .rotationEffect(.degrees(-90))
                        .frame(width: 80, height: 80)
                        .animation(.easeInOut, value: completionRatio)
                    Text(topic.emoji).font(.largeTitle)
                }

                VStack(alignment: .leading, spacing: 6) {
                    Text(topic.subtitle)
                        .font(.subheadline).foregroundColor(.secondary)
                    HStack(spacing: 12) {
                        Label("\(topic.lessons.count) lessons", systemImage: "book.fill")
                        Label("~\(topic.estimatedMinutes) min", systemImage: "clock.fill")
                    }
                    .font(.caption).foregroundColor(topic.color)

                    if completionRatio > 0 {
                        Text("\(progress.completedLessonIds.count) of \(topic.lessons.count) complete")
                            .font(.caption).foregroundColor(.secondary)
                    }
                }
                Spacer()
            }
        }
        .padding()
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .shadow(color: .black.opacity(0.05), radius: 6, x: 0, y: 2)
        .padding(.horizontal)
    }
}

// MARK: - Lesson row

private struct LessonRow: View {
    let lesson: Lesson
    let isUnlocked: Bool
    let isCompleted: Bool
    let color: Color

    var body: some View {
        HStack(spacing: 14) {
            // Status icon
            ZStack {
                Circle()
                    .fill(isCompleted ? color : (isUnlocked ? color.opacity(0.12) : Color.gray.opacity(0.1)))
                    .frame(width: 44, height: 44)
                Image(systemName: isCompleted ? "checkmark" : (isUnlocked ? "play.fill" : "lock.fill"))
                    .font(isCompleted ? .subheadline.bold() : .subheadline)
                    .foregroundColor(isCompleted ? .white : (isUnlocked ? color : .gray))
            }

            VStack(alignment: .leading, spacing: 3) {
                Text("Lesson \(lesson.order)")
                    .font(.caption).foregroundColor(.secondary)
                Text(lesson.title)
                    .font(.subheadline).fontWeight(.semibold)
                    .foregroundColor(isUnlocked ? .primary : .secondary)
                Text("\(lesson.cards.count) cards")
                    .font(.caption2).foregroundColor(.secondary)
            }

            Spacer()

            if isUnlocked && !isCompleted {
                Image(systemName: "chevron.right")
                    .font(.caption).foregroundColor(.secondary)
            }
        }
        .padding(14)
        .background(Color(UIColor.systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .shadow(color: .black.opacity(0.04), radius: 4, x: 0, y: 1)
        .opacity(isUnlocked ? 1.0 : 0.5)
    }
}
