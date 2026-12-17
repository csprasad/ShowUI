//
//  LearningProgressView.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

@MainActor
private struct TopicLearningProgress: Identifiable {
    let topic: any TopicProtocol
    let completed: Int

    var id: UUID { topic.id }
    var total: Int { topic.lessons.count }
    var fraction: Double { total == 0 ? 0 : Double(completed) / Double(total) }
}

struct LearningProgressView: View {
    @EnvironmentObject private var learningStore: LearningStore

    private var totalLessons: Int {
        TopicRegistry.all.reduce(0) { $0 + $1.lessons.count }
    }

    private var completedLessons: Int {
        TopicRegistry.all.reduce(0) { total, topic in
            total + topic.lessons.filter {
                learningStore.isCompleted($0, in: topic)
            }.count
        }
    }

    private var topicProgress: [TopicLearningProgress] {
        TopicRegistry.all.map { topic in
            let completed = topic.lessons.filter {
                learningStore.isCompleted($0, in: topic)
            }.count
            return TopicLearningProgress(topic: topic, completed: completed)
        }
        .sorted {
            if $0.fraction == $1.fraction {
                return $0.topic.title.localizedCaseInsensitiveCompare($1.topic.title) == .orderedAscending
            }
            return $0.fraction > $1.fraction
        }
    }

    private var overallProgress: Double {
        totalLessons == 0 ? 0 : Double(completedLessons) / Double(totalLessons)
    }

    var body: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 24) {
                overview
                topicBreakdown
            }
            .padding(20)
            .padding(.bottom, 28)
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Progress")
        .navigationBarTitleDisplayMode(.large)
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 18) {
            VStack(alignment: .leading, spacing: 5) {
                Text("YOUR LEARNING JOURNEY")
                    .font(.system(size: 9, weight: .bold, design: .rounded))
                    .tracking(1.2)
                    .foregroundStyle(.secondary)
                HStack(alignment: .firstTextBaseline) {
                    Text("Keep building momentum.")
                        .font(.title3.weight(.bold))
                        .tracking(-0.4)
                    Spacer(minLength: 8)
                    Text("\(Int(overallProgress * 100))%")
                        .font(.title2.weight(.bold).monospacedDigit())
                        .foregroundStyle(.primary)
                }
            }

            ProgressView(value: overallProgress)
                .tint(.accentColor)
                .scaleEffect(x: 1, y: 1.5, anchor: .center)

            HStack(spacing: 0) {
                progressMetric(value: "\(completedLessons)", label: "COMPLETED")
                Spacer()
                progressMetric(value: "\(max(totalLessons - completedLessons, 0))", label: "REMAINING")
                Spacer()
                progressMetric(value: "\(TopicRegistry.all.count)", label: "TOPICS")
            }
        }
        .padding(18)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 21, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 21, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.045), lineWidth: 1)
        }
    }

    private func progressMetric(value: String, label: String) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(value)
                .font(.title3.weight(.bold).monospacedDigit())
            Text(label)
                .font(.system(size: 8, weight: .bold, design: .rounded))
                .tracking(0.7)
                .foregroundStyle(.secondary)
        }
    }

    private var topicBreakdown: some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 4) {
                Text("Your library")
                    .font(.title2.weight(.bold))
                    .tracking(-0.4)
                Text("Progress across every topic, including the ones you haven't started.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }

            ForEach(topicProgress) { item in
                NavigationLink {
                    TopicDetailView(topic: item.topic)
                } label: {
                    topicProgressRow(item)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func topicProgressRow(_ item: TopicLearningProgress) -> some View {
        VStack(alignment: .leading, spacing: 11) {
            HStack(spacing: 11) {
                Image(systemName: item.topic.icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(item.topic.accentColor)
                    .frame(width: 38, height: 38)
                    .background(item.topic.color, in: RoundedRectangle(cornerRadius: 11, style: .continuous))

                VStack(alignment: .leading, spacing: 2) {
                    Text(item.topic.title)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(.primary)
                    Text(item.topic.tag)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }

                Spacer()

                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(item.completed)/\(item.total)")
                        .font(.caption.weight(.semibold).monospacedDigit())
                        .foregroundStyle(.primary)
                    Text(item.total > 0 && item.completed == item.total ? "Complete" : item.completed == 0 ? "Not started" : "In progress")
                        .font(.system(size: 9, weight: .medium))
                        .foregroundStyle(.secondary)
                }
            }

            ProgressView(value: item.fraction)
                .tint(item.topic.accentColor)
        }
        .padding(14)
        .background(Color(.secondarySystemGroupedBackground))
        .clipShape(RoundedRectangle(cornerRadius: 17, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 17, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.04), lineWidth: 1)
        }
    }
}
