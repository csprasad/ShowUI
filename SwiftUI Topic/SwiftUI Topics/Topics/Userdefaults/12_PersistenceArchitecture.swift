//
//
//  12_PersistenceArchitecture.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 12: Persistence Architecture
struct UDArchitectureVisual: View {
    @State private var selectedDemo = 0
    let demos = ["Choosing a store", "Unified store", "Common pitfalls"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Persistence architecture", systemImage: "building.columns.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: choosingView
                case 1: unifiedStoreView
                default: pitfallsView
                }
            }
        }
    }

    var choosingView: some View {
        VStack(spacing: 8) {
            Text("Pick the right persistence layer").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)

            ForEach([
                (icon: "slider.horizontal.3",     title: "User preferences",       color: Color.appPurple,
                 use: "Dark mode, font size, language, feature toggles",
                 store: "UserDefaults / @AppStorage"),
                (icon: "lock.fill",               title: "Sensitive credentials",  color: Color(hex: "#E11D48"),
                 use: "Auth tokens, passwords, biometric data, private keys",
                 store: "Keychain"),
                (icon: "folder.fill",             title: "Large / binary data",    color: Color(hex: "#0F766E"),
                 use: "Images, PDFs, exported files, large JSON",
                 store: "FileManager (Documents/Caches)"),
                (icon: "rectangle.stack.fill",    title: "Structured relational",  color: Color(hex: "#1D4ED8"),
                 use: "Lists, relationships, offline-first, complex queries",
                 store: "SwiftData"),
                (icon: "icloud.fill",             title: "Cross-device settings",  color: Color(hex: "#0369A1"),
                 use: "Small preferences synced to all devices",
                 store: "NSUbiquitousKeyValueStore"),
                (icon: "rectangle.on.rectangle",  title: "Scene state",            color: Color(hex: "#4D7C0F"),
                 use: "Draft text, scroll position — per window",
                 store: "@SceneStorage"),
            ], id: \.title) { item in
                HStack(alignment: .top, spacing: 8) {
                    Image(systemName: item.icon).font(.system(size: 12)).foregroundStyle(item.color).frame(width: 18)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(item.title).font(.system(size: 11, weight: .semibold)).foregroundStyle(item.color)
                        Text(item.use).font(.system(size: 9)).foregroundStyle(.secondary)
                        Text("→ \(item.store)").font(.system(size: 9, design: .monospaced)).foregroundStyle(item.color)
                    }
                }
                .padding(7).background(item.color.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    var unifiedStoreView: some View {
        VStack(spacing: 8) {
            codeBlock("""
// Unified settings store — all preferences in one place
@Observable
final class AppSettings {
    // UserDefaults backing — each property persists automatically
    var theme: String {
        get { ud.string(forKey: "theme") ?? "system" }
        set { ud.set(newValue, forKey: "theme") }
    }
    var fontSize: Double {
        get { ud.double(forKey: "fontSize").nonZero ?? 16 }
        set { ud.set(newValue, forKey: "fontSize") }
    }
    var isPro: Bool {
        get { ud.bool(forKey: "isPro") }
        set { ud.set(newValue, forKey: "isPro") }
    }

    // Codable property
    var onboardingProgress: OnboardingState {
        get { ud.codable(forKey: "onboarding") ?? .init() }
        set { ud.setCodable(newValue, forKey: "onboarding") }
    }

    private let ud: UserDefaults
    init(store: UserDefaults = .standard) {
        ud = store
        // Register defaults on first init
        ud.register(defaults: ["theme": "system", "fontSize": 16.0])
    }
}

// Root injection
@main struct App: App {
    @State private var settings = AppSettings()
    var body: some Scene {
        WindowGroup { RootView() }
            .environment(settings)
    }
}

// Usage anywhere
@Environment(AppSettings.self) var settings
settings.theme = "dark"   // persisted immediately
""")
        }
    }

    var pitfallsView: some View {
        VStack(spacing: 8) {
            ForEach([
                (bad: true,  title: "Mutating Codable AppStorage in-place",
                 code: "settings.tags.append(\"swift\")  // ← NOT saved!",
                 fix: "Read, mutate the copy, reassign:\nvar t = settings.tags; t.append(\"swift\"); settings.tags = t"),
                (bad: true,  title: "Using .standard in unit tests",
                 code: "sut = SettingsStore()  // uses .standard — pollutes production",
                 fix: "Inject a UUID-named suite: SettingsStore(store: testSuite)"),
                (bad: true,  title: "Large data in UserDefaults",
                 code: "ud.set(imageData, forKey: \"photo\")  // 3MB image = slow plist",
                 fix: "Write to FileManager, store only the filename in UserDefaults"),
                (bad: true,  title: "Storing sensitive data in UserDefaults",
                 code: "ud.set(authToken, forKey: \"token\")  // plain-text plist!",
                 fix: "Use Keychain: KeychainHelper.save(authToken, for: \"token\")"),
                (bad: false, title: "✓ Correct: injectable + typed + default-safe",
                 code: "@Observable class AppSettings {\n    private let ud: UserDefaults\n    init(store: UserDefaults = .standard) { ud = store }\n    var isDark: Bool {\n        get { ud.bool(forKey: \"dark\") }\n        set { ud.set(newValue, forKey: \"dark\") }\n    }\n}", fix: nil),
            ], id: \.title) { item in
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 6) {
                        Image(systemName: item.bad ? "xmark.circle.fill" : "checkmark.circle.fill")
                            .font(.system(size: 12)).foregroundStyle(item.bad ? Color.animCoral : Color.formGreen)
                        Text(item.title).font(.system(size: 11, weight: .semibold))
                    }
                    Text(item.code).font(.system(size: 8, design: .monospaced))
                        .foregroundStyle(item.bad ? Color.animCoral : Color.formGreen)
                        .padding(5).background(item.bad ? Color(hex: "#FCEBEB") : Color(hex: "#E1F5EE"))
                        .clipShape(RoundedRectangle(cornerRadius: 5))
                    if item.bad, let fix = item.fix {
                        Text("→ \(fix)").font(.system(size: 9)).foregroundStyle(Color.appPurple).padding(.leading, 18)
                    }
                }
                .padding(8).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDArchitectureExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Persistence architecture patterns")
            Text("Good persistence architecture keeps data access testable, the right data in the right store, and avoids the classic pitfalls. A single @Observable settings store injected via .environment is the cleanest SwiftUI pattern.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "One @Observable AppSettings class — all preferences, backed by injected UserDefaults.", color: .appPurple)
                StepRow(number: 2, text: "Inject at root: .environment(settings) — any view reads it, mutations are reflected everywhere.", color: .appPurple)
                StepRow(number: 3, text: "Separate stores by sensitivity: preferences in UserDefaults, secrets in Keychain, files in FileManager.", color: .appPurple)
                StepRow(number: 4, text: "Never in-place mutate Codable AppStorage — read, copy, mutate, reassign the whole value.", color: .appPurple)
                StepRow(number: 5, text: "register(defaults:) in AppSettings.init() — declares all defaults in one place, never overwrites user data.", color: .appPurple)
            }

            CalloutBox(style: .info, title: "The three-layer model", contentBody: "Layer 1 — UserDefaults: user preferences, feature flags, settings, first-launch state. Layer 2 — FileManager: app-generated content, exported files, downloaded assets. Layer 3 — Keychain: credentials, tokens, private data. Each layer has appropriate security, backup, and access characteristics.")

            CodeBlock(code: """
// Production-ready AppSettings
@Observable
final class AppSettings {
    private let store: UserDefaults

    init(store: UserDefaults = .standard) {
        self.store = store
        store.register(defaults: [
            "theme": "system",
            "fontSize": 16.0,
            "schemaVersion": 3,
        ])
    }

    var theme: String {
        get { store.string(forKey: "theme") ?? "system" }
        set { store.set(newValue, forKey: "theme") }
    }

    var fontSize: Double {
        get { max(10, store.double(forKey: "fontSize")) }
        set { store.set(newValue, forKey: "fontSize") }
    }
}

// In tests
let testStore = UserDefaults(suiteName: UUID().uuidString)!
let sut = AppSettings(store: testStore)
sut.theme = "dark"
XCTAssertEqual(sut.theme, "dark")
""")
        }
    }
}

// MARK: - Shared helpers
private extension Double {
    var nonZero: Double? { self == 0 ? nil : self }
}
