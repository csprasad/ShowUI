//
//  HomeView.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var learningStore: LearningStore
    @State private var selectedTag = "All"

    private let allTopics = TopicRegistry.all
    private let columns = [GridItem(.adaptive(minimum: 158), spacing: 14)]

    private var filteredTopics: [any TopicProtocol] {
        allTopics.filter { selectedTag == "All" || $0.tag == selectedTag }
    }

    private var totalLessons: Int {
        allTopics.reduce(0) { $0 + $1.lessons.count }
    }

    private var nextLesson: (topic: any TopicProtocol, lesson: AnyLesson)? {
        for topic in allTopics {
            if let lesson = topic.lessons.first(where: { !learningStore.isCompleted($0, in: topic) }) {
                return (topic, lesson)
            }
        }
        return nil
    }

    private var featuredTopic: (any TopicProtocol)? {
        allTopics.first
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 30) {
                masthead
                introduction
                whatIsInside
                library
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 36)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Explore")
        .navigationBarTitleDisplayMode(.large)
    }

    private var masthead: some View {
        HStack(spacing: 11) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.primary)
                    .frame(width: 38, height: 38)
                Image(systemName: "viewfinder")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(Color(.systemBackground))
            }

            VStack(alignment: .leading, spacing: 1) {
                Text("SHOWUI")
                    .font(.system(size: 14, weight: .black, design: .rounded))
                    .tracking(1.8)
                Text("THE INTERACTIVE SWIFTUI GUIDE")
                    .font(.system(size: 9, weight: .semibold, design: .rounded))
                    .tracking(1.15)
                    .foregroundStyle(.secondary)
            }

            Spacer()

            HStack(spacing: 5) {
                Circle()
                    .fill(Color.green)
                    .frame(width: 6, height: 6)
                Text("LEARN BY DOING")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(0.6)
                    .foregroundStyle(.secondary)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(Color.primary.opacity(0.045), in: Capsule())
        }
        .accessibilityElement(children: .combine)
    }

    private var introduction: some View {
        VStack(alignment: .leading, spacing: 0) {
            ZStack(alignment: .topTrailing) {
                RoundedRectangle(cornerRadius: 28, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: "#172554"), Color(hex: "#312E81"), Color(hex: "#4338CA")],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )

                Circle()
                    .fill(.white.opacity(0.07))
                    .frame(width: 190, height: 190)
                    .offset(x: 55, y: -65)

                Circle()
                    .stroke(.white.opacity(0.12), lineWidth: 1)
                    .frame(width: 230, height: 230)
                    .offset(x: 80, y: -88)

                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 7) {
                        Image(systemName: "sparkles")
                            .font(.caption.weight(.bold))
                        Text("A BETTER WAY TO LEARN SWIFTUI")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .tracking(1.05)
                    }
                    .foregroundStyle(.white.opacity(0.76))

                    Text("Don't just read\nSwiftUI. See it.")
                        .font(.system(size: 34, weight: .bold, design: .rounded))
                        .tracking(-1.2)
                        .foregroundStyle(.white)
                        .fixedSize(horizontal: false, vertical: true)

                    Text("An interactive learning library for iOS developers. Explore concepts, change real examples, and understand what your code actually does.")
                        .font(.subheadline)
                        .foregroundStyle(.white.opacity(0.78))
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)

                    primaryAction
                        .padding(.top, 2)
                }
                .padding(24)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
            .accessibilityElement(children: .contain)

            HStack(spacing: 0) {
                heroMetric(value: "\(allTopics.count)", label: "TOPICS")
                metricDivider
                heroMetric(value: "\(totalLessons)", label: "INTERACTIVE LESSONS")
                metricDivider
                heroMetric(value: "See + try", label: "INTERACTIVE")
            }
            .padding(.top, 18)
        }
    }


    @ViewBuilder
    private var primaryAction: some View {
        if let nextLesson {
            NavigationLink {
                LessonDetailView(lesson: nextLesson.lesson, topic: nextLesson.topic)
            } label: {
                HStack(spacing: 9) {
                    Text(learningStore.completedLessonIDs.isEmpty ? "Start learning" : "Continue learning")
                        .font(.subheadline.weight(.bold))
                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.bold))
                }
                .foregroundStyle(Color.indigo)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.white, in: Capsule())
            }
            .buttonStyle(.plain)
        } else if let featuredTopic {
            NavigationLink {
                TopicDetailView(topic: featuredTopic)
            } label: {
                HStack(spacing: 9) {
                    Text("Explore the library")
                        .font(.subheadline.weight(.bold))
                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.bold))
                }
                .foregroundStyle(Color.indigo)
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(.white, in: Capsule())
            }
            .buttonStyle(.plain)
        }
    }

    private var metricDivider: some View {
        Rectangle()
            .fill(Color.primary.opacity(0.09))
            .frame(width: 1, height: 30)
    }

    private func heroMetric(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(.system(size: 20, weight: .bold, design: .rounded))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .foregroundStyle(.primary)
            Text(label)
                .font(.system(size: 8, weight: .bold, design: .rounded))
                .tracking(0.65)
                .foregroundStyle(.secondary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private var whatIsInside: some View {
        VStack(alignment: .leading, spacing: 14) {
            sectionHeading(eyebrow: "HOW IT WORKS", title: "Understand by interacting")

            HStack(alignment: .top, spacing: 12) {
                learningPillar(
                    icon: "hand.tap",
                    tint: Color(hex: "#2563EB"),
                    title: "Explore",
                    detail: "See concepts in action."
                )
                learningPillar(
                    icon: "slider.horizontal.3",
                    tint: Color(hex: "#7C3AED"),
                    title: "Experiment",
                    detail: "Change values and observe."
                )
                learningPillar(
                    icon: "lightbulb",
                    tint: Color(hex: "#D97706"),
                    title: "Understand",
                    detail: "Connect behavior to code."
                )
            }
        }
    }

    private func learningPillar(icon: String, tint: Color, title: String, detail: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 36, height: 36)
                .background(tint.opacity(0.11), in: RoundedRectangle(cornerRadius: 11, style: .continuous))

            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundStyle(.primary)

            Text(detail)
                .font(.caption)
                .foregroundStyle(.secondary)
                .lineSpacing(2)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(13)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 17, style: .continuous))
    }

    private var library: some View {
        VStack(alignment: .leading, spacing: 16) {
            sectionHeading(
                eyebrow: "THE LIBRARY",
                title: selectedTag == "All" ? "Explore the topics" : selectedTag
            )

            categoryPicker

            HStack {
                Text(selectedTag == "All" ? "All learning paths" : "Filtered topics")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                Spacer()
                Text("\(filteredTopics.count) topics")
                    .font(.caption.weight(.medium).monospacedDigit())
                    .foregroundStyle(.tertiary)
            }
            .padding(.top, 2)

            if filteredTopics.isEmpty {
                ContentUnavailableView(
                    "No topics in this category",
                    systemImage: "square.grid.2x2",
                    description: Text("Choose another category to continue exploring.")
                )
            } else {
                LazyVGrid(columns: columns, spacing: 14) {
                    ForEach(filteredTopics, id: \.id) { topic in
                        NavigationLink {
                            TopicDetailView(topic: topic)
                        } label: {
                            TopicCard(topic: topic)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func sectionHeading(eyebrow: String, title: String) -> some View {
        VStack(alignment: .leading, spacing: 5) {
            Text(eyebrow)
                .font(.system(size: 9, weight: .bold, design: .rounded))
                .tracking(1.3)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.title2.weight(.bold))
                .tracking(-0.45)
                .foregroundStyle(.primary)
        }
    }

    private var categoryPicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(TopicRegistry.availableTags, id: \.self) { tag in
                    FilterChip(text: tag, isSelected: selectedTag == tag) {
                        withAnimation(.snappy(duration: 0.22)) {
                            selectedTag = tag
                        }
                    }
                }
            }
            .padding(.vertical, 2)
        }
        .contentMargins(.trailing, 2)
    }
}
