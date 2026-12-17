//
//  LearningStore.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

@MainActor
final class LearningStore: ObservableObject {
    @Published private(set) var bookmarkedLessonIDs: Set<String>
    @Published private(set) var completedLessonIDs: Set<String>

    private let defaults: UserDefaults
    private let bookmarksKey = "showui.learning.bookmarks.v1"
    private let completedKey = "showui.learning.completed.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        bookmarkedLessonIDs = Set(defaults.stringArray(forKey: bookmarksKey) ?? [])
        completedLessonIDs = Set(defaults.stringArray(forKey: completedKey) ?? [])
    }

    func isBookmarked(_ lesson: AnyLesson, in topic: any TopicProtocol) -> Bool {
        bookmarkedLessonIDs.contains(Self.identifier(for: lesson, in: topic))
    }

    func isCompleted(_ lesson: AnyLesson, in topic: any TopicProtocol) -> Bool {
        completedLessonIDs.contains(Self.identifier(for: lesson, in: topic))
    }

    func toggleBookmark(_ lesson: AnyLesson, in topic: any TopicProtocol) {
        let identifier = Self.identifier(for: lesson, in: topic)
        if bookmarkedLessonIDs.contains(identifier) {
            bookmarkedLessonIDs.remove(identifier)
        } else {
            bookmarkedLessonIDs.insert(identifier)
        }
        defaults.set(bookmarkedLessonIDs.sorted(), forKey: bookmarksKey)
    }

    func setCompleted(_ isCompleted: Bool, for lesson: AnyLesson, in topic: any TopicProtocol) {
        let identifier = Self.identifier(for: lesson, in: topic)
        if isCompleted {
            completedLessonIDs.insert(identifier)
        } else {
            completedLessonIDs.remove(identifier)
        }
        defaults.set(completedLessonIDs.sorted(), forKey: completedKey)
    }

    nonisolated static func identifier(for lesson: AnyLesson, in topic: any TopicProtocol) -> String {
        "\(slug(topic.title))-\(lesson.number)-\(slug(lesson.title))"
    }

    private nonisolated static func slug(_ value: String) -> String {
        value.lowercased()
            .split(whereSeparator: { !$0.isLetter && !$0.isNumber })
            .joined(separator: "-")
    }
}
