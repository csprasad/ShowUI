//
//
//  UserdefaultspersistenceTopic.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - UserDefaults & Persistence Topic
struct UserDefaultsPersistenceTopic: TopicProtocol {
    let id          = UUID()
    let title       = "UserDefaults & Persistence"
    let subtitle    = "UserDefaults, @AppStorage, Codable, file system, Keychain, property wrappers and migration"
    let icon        = "externaldrive.fill"
    let color       = Color(hex: "#F5F0FF")
    let accentColor = Color(hex: "#5B21B6")
    let tag         = "Foundations"

    @MainActor
    var lessons: [AnyLesson] {
        UserDefaultsPersistenceLessons.all.map { AnyLesson($0) }
    }
}

enum UserDefaultsPersistenceLessons {
    @MainActor
    static let all: [any LessonProtocol] = [
        UDLesson(number:  1, title: "UserDefaults fundamentals",    subtitle: "set/get, supported types, standard vs custom suite, synchronize",              icon: "tray.and.arrow.down.fill",             visual: AnyView(UDFundamentalsVisual()),       explanation: AnyView(UDFundamentalsExplanation())),
        UDLesson(number:  2, title: "@AppStorage deep dive",        subtitle: "Binding to UserDefaults, supported types, suite, onChange, limitations",        icon: "at.badge.plus",                        visual: AnyView(UDAppStorageVisual()),          explanation: AnyView(UDAppStorageExplanation())),
        UDLesson(number:  3, title: "Codable types in UserDefaults",subtitle: "Encoding/decoding structs, arrays, enums via JSON in UserDefaults",             icon: "curlybraces.square.fill",              visual: AnyView(UDCodableVisual()),             explanation: AnyView(UDCodableExplanation())),
        UDLesson(number:  4, title: "Custom property wrappers",     subtitle: "Build @Persisted, @UserDefault wrappers, generics, Combine publishing",         icon: "wand.and.stars",                       visual: AnyView(UDPropertyWrapperVisual()),     explanation: AnyView(UDPropertyWrapperExplanation())),
        UDLesson(number:  5, title: "File system persistence",      subtitle: "FileManager, Documents, Caches, tmp directories, read/write Data & JSON",       icon: "folder.fill",                          visual: AnyView(UDFileSystemVisual()),          explanation: AnyView(UDFileSystemExplanation())),
        UDLesson(number:  6, title: "Keychain fundamentals",        subtitle: "SecItem API, storing sensitive data, kSecAttr keys, error handling",            icon: "lock.fill",                            visual: AnyView(UDKeychainVisual()),            explanation: AnyView(UDKeychainExplanation())),
        UDLesson(number:  7, title: "App Groups & sharing",         subtitle: "Shared containers between app & extensions, UserDefaults suite, CFPreferences",  icon: "rectangle.stack.fill",                 visual: AnyView(UDAppGroupsVisual()),           explanation: AnyView(UDAppGroupsExplanation())),
        UDLesson(number:  8, title: "iCloud key-value store",       subtitle: "NSUbiquitousKeyValueStore, sync across devices, conflict, limits",              icon: "icloud.fill",                          visual: AnyView(UDiCloudKVSVisual()),           explanation: AnyView(UDiCloudKVSExplanation())),
        UDLesson(number:  9, title: "@SceneStorage & state restore",subtitle: "Per-scene persistence, restoration identifiers, supported types, caveats",       icon: "rectangle.on.rectangle.angled.fill",   visual: AnyView(UDSceneStorageVisual()),        explanation: AnyView(UDSceneStorageExplanation())),
        UDLesson(number: 10, title: "Migration & versioning",       subtitle: "Schema versioning, value migration, firstLaunch detection, reset strategy",     icon: "arrow.triangle.2.circlepath.circle.fill", visual: AnyView(UDMigrationVisual()),        explanation: AnyView(UDMigrationExplanation())),
        UDLesson(number: 11, title: "Testing persistence code",     subtitle: "In-memory suite, dependency injection, mock stores, isolating tests",           icon: "checkmark.seal.fill",                  visual: AnyView(UDTestingVisual()),             explanation: AnyView(UDTestingExplanation())),
        UDLesson(number: 12, title: "Persistence architecture",     subtitle: "Choosing the right store, unified store pattern, @Observable + Codable, pitfalls", icon: "building.columns.fill",             visual: AnyView(UDArchitectureVisual()),        explanation: AnyView(UDArchitectureExplanation())),
    ]
}

struct UDLesson: LessonProtocol {
    let id          = UUID()
    let number:     Int
    let title:      String
    let subtitle:   String
    let icon:       String
    let visual:     AnyView
    let explanation: AnyView
}

extension Color {
    static let udPurple      = Color(hex: "#5B21B6")
    static let udPurpleLight = Color(hex: "#F5F0FF")
    static let udViolet      = Color(hex: "#7C3AED")
}
