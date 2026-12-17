//
//  SearchView.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

private struct SearchMatch: Identifiable {
    let id: String
    let topic: any TopicProtocol
    let lesson: AnyLesson?
}

struct SearchView: View {
    @State private var query = ""

    private var matches: [SearchMatch] {
        let term = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !term.isEmpty else { return [] }

        var results: [SearchMatch] = []

        for topic in TopicRegistry.all {
            let topicMatches = [topic.title, topic.subtitle, topic.tag]
                .contains { $0.localizedCaseInsensitiveContains(term) }

            if topicMatches {
                results.append(SearchMatch(id: "topic-\(topic.title)", topic: topic, lesson: nil))
            }

            for lesson in topic.lessons where
                lesson.title.localizedCaseInsensitiveContains(term) ||
                lesson.subtitle.localizedCaseInsensitiveContains(term) {
                results.append(SearchMatch(
                    id: LearningStore.identifier(for: lesson, in: topic),
                    topic: topic,
                    lesson: lesson
                ))
            }
        }
        return results
    }

    var body: some View {
        Group {
            if query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                ContentUnavailableView(
                    "Find your next concept",
                    systemImage: "magnifyingglass",
                    description: Text("Search topics, SwiftUI concepts, lesson titles and explanations.")
                )
            } else if matches.isEmpty {
                ContentUnavailableView.search(text: query)
            } else {
                ScrollView(showsIndicators: false) {
                    LazyVStack(spacing: 9) {
                        HStack {
                            Text("RESULTS")
                                .font(.system(size: 9, weight: .bold, design: .rounded))
                                .tracking(1.2)
                                .foregroundStyle(.secondary)
                            Spacer()
                            Text("\(matches.count) found")
                                .font(.caption.monospacedDigit())
                                .foregroundStyle(.tertiary)
                        }
                        .padding(.bottom, 4)

                        ForEach(matches) { match in
                            NavigationLink {
                                if let lesson = match.lesson {
                                    LessonDetailView(lesson: lesson, topic: match.topic)
                                } else {
                                    TopicDetailView(topic: match.topic)
                                }
                            } label: {
                                SearchMatchRow(match: match)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(20)
                }
            }
        }
        .background(Color(.systemGroupedBackground))
        .navigationTitle("Search")
        .navigationBarTitleDisplayMode(.large)
        .searchable(text: $query, prompt: "Topics, concepts and lessons")
    }
}

private struct SearchMatchRow: View {
    let match: SearchMatch

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: match.lesson?.icon ?? match.topic.icon)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(match.topic.accentColor)
                .frame(width: 42, height: 42)
                .background(match.topic.color, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(match.lesson?.title ?? match.topic.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                Text(match.lesson == nil ? match.topic.subtitle : "\(match.topic.title)  ·  \(match.lesson?.subtitle ?? "")")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
            }

            Spacer(minLength: 4)
            Image(systemName: "arrow.up.right")
                .font(.caption.weight(.semibold))
                .foregroundStyle(.tertiary)
        }
        .padding(13)
        .background(Color(.secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.04), lineWidth: 1)
        }
    }
}
