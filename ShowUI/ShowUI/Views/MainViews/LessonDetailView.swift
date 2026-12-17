//
//  LessonDetailView.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct LessonDetailView: View {
    let lesson: AnyLesson
    let topic: any TopicProtocol

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var learningStore: LearningStore

    private var lessonIndex: Int? {
        topic.lessons.firstIndex { $0.id == lesson.id }
    }

    private var previousLesson: AnyLesson? {
        guard let index = lessonIndex, index > 0 else { return nil }
        return topic.lessons[index - 1]
    }

    private var nextLesson: AnyLesson? {
        guard let index = lessonIndex, index + 1 < topic.lessons.count else { return nil }
        return topic.lessons[index + 1]
    }

    private var isBookmarked: Bool {
        learningStore.isBookmarked(lesson, in: topic)
    }

    private var isCompleted: Bool {
        learningStore.isCompleted(lesson, in: topic)
    }

    private var lessonPosition: String {
        guard let index = lessonIndex else { return "LESSON \(lesson.number)" }
        return "LESSON \(index + 1) OF \(topic.lessons.count)"
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 0) {
                lessonHeader
                    .padding(.horizontal, 20)
                    .padding(.top, 20)
                    .padding(.bottom, 18)

                lessonActions
                    .padding(.horizontal, 20)
                    .padding(.bottom, 24)

                lesson.visual
                    .padding(.bottom, 30)

                explanationHeading
                    .padding(.horizontal, 20)
                    .padding(.bottom, 12)

                lesson.explanation
                    .padding(.horizontal, 20)
                    .padding(.bottom, 30)

                lessonNavigation
                    .padding(.horizontal, 20)
                    .padding(.bottom, 40)
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Label(topic.title, systemImage: "chevron.left")
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(topic.accentColor)
                }
            }
        }
    }

    private var lessonHeader: some View {
        VStack(alignment: .leading, spacing: 13) {
            HStack(spacing: 8) {
                Text(topic.title.uppercased())
                    .foregroundStyle(topic.accentColor)
                Text("/")
                    .foregroundStyle(.tertiary)
                Text(lessonPosition)
                    .foregroundStyle(.secondary)
            }
            .font(.system(size: 9, weight: .bold, design: .rounded))
            .tracking(0.9)

            HStack(alignment: .top, spacing: 13) {
                Image(systemName: lesson.icon)
                    .font(.system(size: 22, weight: .semibold))
                    .foregroundStyle(topic.accentColor)
                    .frame(width: 52, height: 52)
                    .background(topic.color, in: RoundedRectangle(cornerRadius: 15, style: .continuous))

                VStack(alignment: .leading, spacing: 6) {
                    Text(lesson.title)
                        .font(.title2.weight(.bold))
                        .tracking(-0.5)
                        .foregroundStyle(.primary)
                        .fixedSize(horizontal: false, vertical: true)

                    Text(lesson.subtitle)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .lineSpacing(3)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }

            if isCompleted {
                Label("Completed", systemImage: "checkmark.seal.fill")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(topic.accentColor)
            }
        }
    }

    private var lessonActions: some View {
        HStack(spacing: 10) {
            Button {
                learningStore.toggleBookmark(lesson, in: topic)
            } label: {
                Label(isBookmarked ? "Saved" : "Save", systemImage: isBookmarked ? "bookmark.fill" : "bookmark")
                    .frame(maxWidth: .infinity)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.bordered)
            .tint(topic.accentColor)

            Button {
                withAnimation(.snappy(duration: 0.2)) {
                    learningStore.setCompleted(!isCompleted, for: lesson, in: topic)
                }
            } label: {
                Label(isCompleted ? "Completed" : "Mark complete", systemImage: isCompleted ? "checkmark.circle.fill" : "checkmark.circle")
                    .frame(maxWidth: .infinity)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.borderedProminent)
            .tint(topic.accentColor)
        }
        .font(.subheadline.weight(.semibold))
    }

    private var explanationHeading: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("THE CONCEPT")
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .tracking(1.1)
                .foregroundStyle(topic.accentColor)
            Text("What's happening here")
                .font(.title3.weight(.bold))
                .tracking(-0.3)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private var lessonNavigation: some View {
        VStack(spacing: 12) {
            if let nextLesson {
                NavigationLink {
                    LessonDetailView(lesson: nextLesson, topic: topic)
                } label: {
                    HStack(spacing: 12) {
                        VStack(alignment: .leading, spacing: 5) {
                            Text("UP NEXT")
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .tracking(1)
                                .foregroundStyle(.secondary)
                            Text(nextLesson.title)
                                .font(.subheadline.weight(.bold))
                                .foregroundStyle(.primary)
                                .multilineTextAlignment(.leading)
                        }
                        Spacer(minLength: 4)
                        Image(systemName: "arrow.right")
                            .font(.subheadline.weight(.bold))
                            .foregroundStyle(topic.accentColor)
                            .frame(width: 34, height: 34)
                            .background(topic.color, in: Circle())
                    }
                    .padding(16)
                    .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
                }
                .buttonStyle(.plain)
            } else {
                Label("You've reached the end of this topic", systemImage: "flag.checkered")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(topic.accentColor)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(16)
                    .background(topic.color, in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            }

            if let previousLesson {
                NavigationLink {
                    LessonDetailView(lesson: previousLesson, topic: topic)
                } label: {
                    Label("Previous lesson", systemImage: "arrow.left")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .buttonStyle(.plain)
            }
        }
    }
}
