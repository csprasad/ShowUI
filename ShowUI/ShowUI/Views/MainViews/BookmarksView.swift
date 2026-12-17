//
//  BookmarksView.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

private struct SavedLesson: Identifiable {
    let topic: any TopicProtocol
    let lesson: AnyLesson

    var id: String {
        LearningStore.identifier(for: lesson, in: topic)
    }
}

struct BookmarksView: View {
    @EnvironmentObject private var learningStore: LearningStore

    private var savedLessons: [SavedLesson] {
        TopicRegistry.all.flatMap { topic in
            topic.lessons.compactMap { lesson in
                learningStore.isBookmarked(lesson, in: topic)
                    ? SavedLesson(topic: topic, lesson: lesson)
                    : nil
            }
        }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                if savedLessons.isEmpty {
                    ContentUnavailableView(
                        "Your reading list is empty",
                        systemImage: "bookmark",
                        description: Text("Save useful lessons as you explore. They'll be collected here for quick access.")
                    )
                    .frame(maxWidth: .infinity, minHeight: 340)
                } else {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("YOUR PERSONAL LIBRARY")
                            .font(.system(size: 9, weight: .bold, design: .rounded))
                            .tracking(1.2)
                            .foregroundStyle(.secondary)
                        Text("Saved for later")
                            .font(.title2.weight(.bold))
                        Text("\(savedLessons.count) saved \(savedLessons.count == 1 ? "lesson" : "lessons")")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                    .padding(.bottom, 2)

                    LazyVStack(spacing: 10) {
                        ForEach(savedLessons) { saved in
                            NavigationLink {
                                LessonDetailView(lesson: saved.lesson, topic: saved.topic)
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: saved.lesson.icon)
                                        .font(.system(size: 17, weight: .semibold))
                                        .foregroundStyle(saved.topic.accentColor)
                                        .frame(width: 42, height: 42)
                                        .background(saved.topic.color, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

                                    VStack(alignment: .leading, spacing: 3) {
                                        Text(saved.lesson.title)
                                            .font(.subheadline.weight(.semibold))
                                            .foregroundStyle(.primary)
                                            .multilineTextAlignment(.leading)
                                        Text("\(saved.topic.title)  ·  Lesson \(saved.lesson.number)")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer(minLength: 6)
                                    Image(systemName: learningStore.isCompleted(saved.lesson, in: saved.topic) ? "checkmark.circle.fill" : "arrow.up.right")
                                        .font(.subheadline.weight(.semibold))
                                        .foregroundStyle(saved.topic.accentColor)
                                }
                                .padding(14)
                                .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: 17, style: .continuous)
                                        .strokeBorder(Color.primary.opacity(0.04), lineWidth: 1)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
            .padding(20)
            .padding(.bottom, 28)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Saved")
        .navigationBarTitleDisplayMode(.large)
    }
}
