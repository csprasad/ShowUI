//
//  TopicDetailView.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct TopicDetailView: View {
    let topic: any TopicProtocol

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var learningStore: LearningStore

    private var completedCount: Int {
        topic.lessons.filter { learningStore.isCompleted($0, in: topic) }.count
    }

    private var progress: Double {
        topic.lessons.isEmpty ? 0 : Double(completedCount) / Double(topic.lessons.count)
    }

    private var hasSections: Bool {
        !topic.lessons.isEmpty && topic.lessons.allSatisfy { $0.section != nil }
    }

    private var nextLesson: AnyLesson? {
        topic.lessons.first { !learningStore.isCompleted($0, in: topic) }
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 22) {
                topicHeader
                    .padding(.horizontal, 20)
                    .padding(.top, 18)

                if let nextLesson {
                    continueCard(nextLesson)
                        .padding(.horizontal, 20)
                }

                if topic.lessons.isEmpty {
                    EmptyLessonsView()
                } else {
                    lessonList
                }
            }
            .padding(.bottom, 36)
        }
        .background(Color(.systemGroupedBackground))
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button(action: { dismiss() }) {
                    Label("Explore", systemImage: "chevron.left")
                        .labelStyle(.titleAndIcon)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(topic.accentColor)
                }
            }
        }
    }

    private var topicHeader: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 13) {
                Image(systemName: topic.icon)
                    .font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(topic.accentColor)
                    .frame(width: 58, height: 58)
                    .background(topic.color, in: RoundedRectangle(cornerRadius: 17, style: .continuous))

                VStack(alignment: .leading, spacing: 5) {
                    TagBadge(text: topic.tag, color: topic.accentColor)
                    Text(topic.title)
                        .font(.title2.weight(.bold))
                        .tracking(-0.45)
                        .foregroundStyle(.primary)
                }
                Spacer(minLength: 0)
            }

            Text(topic.subtitle)
                .font(.body)
                .foregroundStyle(.secondary)
                .lineSpacing(3)

            VStack(alignment: .leading, spacing: 9) {
                HStack {
                    Text("YOUR PROGRESS")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(1)
                        .foregroundStyle(.secondary)
                    Spacer()
                    Text("\(completedCount) of \(topic.lessons.count) lessons")
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.secondary)
                    Text("\(Int(progress * 100))%")
                        .font(.caption.weight(.bold).monospacedDigit())
                        .foregroundStyle(topic.accentColor)
                }
                ProgressView(value: progress)
                    .tint(topic.accentColor)
            }
            .padding(15)
            .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
    }

    private func continueCard(_ lesson: AnyLesson) -> some View {
        NavigationLink {
            LessonDetailView(lesson: lesson, topic: topic)
        } label: {
            HStack(spacing: 12) {
                Image(systemName: "play.fill")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 38, height: 38)
                    .background(topic.accentColor, in: Circle())

                VStack(alignment: .leading, spacing: 3) {
                    Text(completedCount == 0 ? "START LEARNING" : "CONTINUE LEARNING")
                        .font(.system(size: 9, weight: .bold, design: .rounded))
                        .tracking(0.9)
                        .foregroundStyle(.secondary)
                    Text(lesson.title)
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(.primary)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)
                Image(systemName: "arrow.right")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(topic.accentColor)
            }
            .padding(14)
            .background(topic.accentColor.opacity(0.07), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: 17, style: .continuous)
                    .strokeBorder(topic.accentColor.opacity(0.15), lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
    }

    private var lessonList: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .firstTextBaseline) {
                Text("Lesson library")
                    .font(.title3.weight(.bold))
                Spacer()
                Text("\(topic.lessons.count) LESSONS")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(0.8)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 20)

            LazyVStack(alignment: .leading, spacing: 9) {
                if hasSections {
                    ForEach(groupedLessons, id: \.section) { group in
                        sectionHeader(group.section)
                        ForEach(group.lessons) { lesson in
                            lessonLink(lesson)
                        }
                        .padding(.bottom, 5)
                    }
                } else {
                    ForEach(topic.lessons) { lesson in
                        lessonLink(lesson)
                    }
                }
            }
            .padding(.horizontal, 20)
        }
    }

    private func lessonLink(_ lesson: AnyLesson) -> some View {
        NavigationLink {
            LessonDetailView(lesson: lesson, topic: topic)
        } label: {
            LessonRowCard(
                lesson: lesson,
                accentColor: topic.accentColor,
                isCompleted: learningStore.isCompleted(lesson, in: topic)
            )
        }
        .buttonStyle(.plain)
    }

    private func sectionHeader(_ title: String) -> some View {
        HStack(spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(topic.accentColor)
                .frame(width: 3, height: 13)
            Text(title)
                .font(.caption.weight(.bold))
                .foregroundStyle(.secondary)
            Spacer()
        }
        .padding(.top, 14)
        .padding(.bottom, 2)
    }

    private struct LessonGroup {
        let section: String
        let lessons: [AnyLesson]
    }

    private var groupedLessons: [LessonGroup] {
        var order: [String] = []
        var groups: [String: [AnyLesson]] = [:]

        for lesson in topic.lessons {
            guard let section = lesson.section else { continue }
            if groups[section] == nil { order.append(section) }
            groups[section, default: []].append(lesson)
        }

        return order.map { LessonGroup(section: $0, lessons: groups[$0] ?? []) }
    }
}
