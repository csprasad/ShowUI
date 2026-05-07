//
//
//  4_CustomPropertyWrappers.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 4: Custom Property Wrappers
// A real working @Persisted property wrapper
@propertyWrapper
struct Persisted<T: Codable> {
    let key: String
    let defaultValue: T
    let store: UserDefaults

    init(_ key: String, default defaultValue: T, store: UserDefaults = .standard) {
        self.key          = key
        self.defaultValue = defaultValue
        self.store        = store
    }

    var wrappedValue: T {
        get {
            guard let data = store.data(forKey: key),
                  let decoded = try? JSONDecoder().decode(T.self, from: data)
            else { return defaultValue }
            return decoded
        }
        // Change 'set' to 'nonmutating set'
        nonmutating set {
            if let data = try? JSONEncoder().encode(newValue) {
                store.set(data, forKey: key)
            }
        }
    }

    var projectedValue: Persisted<T> { self }
}

struct UDPropertyWrapperVisual: View {
    @State private var selectedDemo = 0
    @State private var counterA = 0
    @State private var counterB = 0
    @State private var wrapperLog: [String] = []

    // Using our real @Persisted wrapper
    @Persisted("pw_score", default: 0) var persistedScore
    @Persisted("pw_name",  default: "Alice") var persistedName

    @State private var liveScore = 0
    @State private var liveName  = ""

    let demos = ["@Persisted demo", "Implementation", "Combine variant"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Custom property wrappers", systemImage: "wand.and.stars")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: persistedDemoView
                case 1: implementationView
                default: combineVariantView
                }
            }
        }
        .onAppear {
            liveScore = persistedScore
            liveName  = persistedName
        }
    }

    var persistedDemoView: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "wand.and.stars").foregroundStyle(Color.appPurple).font(.system(size: 11))
                Text("@Persisted works for any Codable type — survives app restarts")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))

            // Name field
            HStack(spacing: 8) {
                Text("Name:").font(.system(size: 12)).foregroundStyle(.secondary).frame(width: 44)
                TextField("Persisted name…", text: $liveName)
                    .textFieldStyle(.roundedBorder).font(.system(size: 12))
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                Button("Save") {
                    persistedName = liveName
                    withAnimation { wrapperLog.insert("@Persisted name = \"\(liveName)\"", at: 0) }
                }.udActionButton(Color.appPurple)
            }

            // Score
            HStack(spacing: 8) {
                Text("Score:").font(.system(size: 12)).foregroundStyle(.secondary).frame(width: 44)
                Stepper("\(liveScore)", value: $liveScore, in: 0...999)
                Button("Save") {
                    persistedScore = liveScore
                    withAnimation { wrapperLog.insert("@Persisted score = \(liveScore)", at: 0) }
                }.udActionButton(.appPurple)
                Button("Load") {
                    liveScore = persistedScore
                    withAnimation { wrapperLog.insert("loaded score = \(persistedScore)", at: 0) }
                }.udActionButton(Color(hex: "#0F766E"))
            }

            // Log
            VStack(alignment: .leading, spacing: 3) {
                ForEach(wrapperLog.prefix(4), id: \.self) { e in
                    Text(e).font(.system(size: 10, design: .monospaced)).foregroundStyle(.secondary)
                }
                if wrapperLog.isEmpty { Text("(save a value to see log)").font(.system(size: 10)).foregroundStyle(Color(.systemGray4)) }
            }
            .frame(maxWidth: .infinity, minHeight: 40, alignment: .topLeading)
            .padding(8).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))

            codeBlock("""
// Usage — any Codable type
class AppState {
    @Persisted("highScore",  default: 0)   var highScore: Int
    @Persisted("username",   default: "")  var username: String
    @Persisted("bookmarks",  default: [])  var bookmarks: [Bookmark]
    @Persisted("lastOpened", default: nil) var lastOpened: Date?
}
""")
        }
    }

    var implementationView: some View {
        VStack(spacing: 8) {
            codeBlock("""
@propertyWrapper
struct Persisted<T: Codable> {
    let key: String
    let defaultValue: T
    let store: UserDefaults

    init(_ key: String,
         default defaultValue: T,
         store: UserDefaults = .standard) {
        self.key          = key
        self.defaultValue = defaultValue
        self.store        = store
    }

    var wrappedValue: T {
        get {
            guard
                let data = store.data(forKey: key),
                let decoded = try? JSONDecoder()
                    .decode(T.self, from: data)
            else { return defaultValue }
            return decoded
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                store.set(data, forKey: key)
            }
        }
    }

    // projectedValue → $wrapper.key, etc.
    var projectedValue: Persisted<T> { self }
}
""")

            primitiveVariantBlock
        }
    }

    var primitiveVariantBlock: some View {
        VStack(alignment: .leading, spacing: 5) {
            Text("Primitive variant (no JSON overhead)").font(.system(size: 10, weight: .semibold)).foregroundStyle(Color.appPurple)
            codeBlock("""
// For Bool/Int/String/Double — skip JSON
@propertyWrapper
struct UserDefault<T> {
    let key: String; let default: T
    var wrappedValue: T {
        get { UserDefaults.standard.object(forKey: key) as? T ?? `default` }
        set { UserDefaults.standard.set(newValue, forKey: key) }
    }
}
@UserDefault(key: "isDark", default: false) var isDark: Bool
""")
        }
    }

    var combineVariantView: some View {
        VStack(spacing: 8) {
            Text("Publishing changes through @Persisted").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)
            codeBlock("""
// Combine-aware @Persisted
// Wraps an @Observable class to publish changes

@Observable
class SettingsStore {
    // Each property backed by UserDefaults
    var isDarkMode: Bool {
        get { UserDefaults.standard.bool(forKey: "dark") }
        set { UserDefaults.standard.set(newValue, forKey: "dark") }
    }
    var fontSize: Double {
        get { UserDefaults.standard.double(forKey: "size").nonZero ?? 16 }
        set { UserDefaults.standard.set(newValue, forKey: "size") }
    }
    var username: String {
        get { UserDefaults.standard.string(forKey: "user") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "user") }
    }
}
// @Observable automatically publishes changes
// Views re-render when any property mutates
// Values persist via UserDefaults automatically

// Register defaults on first launch
UserDefaults.standard.register(defaults: [
    "dark": false,
    "size": 16.0,
    "user": "Guest",
])
""")

            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill").foregroundStyle(Color.appPurple).font(.system(size: 11))
                Text("register(defaults:) sets initial values that are returned when keys don't exist, without overwriting existing values.")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))
        }
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDPropertyWrapperExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Custom property wrappers for persistence")
            Text("Property wrappers encapsulate the encode/decode boilerplate into a reusable @Persisted annotation. Once defined, any Codable property can be automatically persisted with zero repetitive code at the call site.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "@propertyWrapper struct — wrappedValue getter/setter handles encode/decode.", color: .appPurple)
                StepRow(number: 2, text: "Generic <T: Codable> — one wrapper works for Bool, Int, custom structs, arrays.", color: .appPurple)
                StepRow(number: 3, text: "defaultValue parameter — returned when key is missing. Never overrides existing data.", color: .appPurple)
                StepRow(number: 4, text: "projectedValue — accessed via $wrapper. Can expose metadata (key name, store reference).", color: .appPurple)
                StepRow(number: 5, text: "UserDefaults.register(defaults:) — sets fallback values for unset keys. Call in AppDelegate / App.init.", color: .appPurple)
            }

            CalloutBox(style: .success, title: "register(defaults:) for factory defaults", contentBody: "UserDefaults.standard.register(defaults: [\"key\": value]) sets values that are returned when a key has never been explicitly set. Unlike set(), register() does NOT overwrite user-modified values. Use it in App.init() to declare all your app's default settings in one place.")

            CodeBlock(code: """
// Define once
@propertyWrapper
struct Persisted<T: Codable> {
    let key: String; let defaultValue: T

    var wrappedValue: T {
        get {
            guard let data = UserDefaults.standard.data(forKey: key),
                  let v = try? JSONDecoder().decode(T.self, from: data)
            else { return defaultValue }
            return v
        }
        set {
            if let data = try? JSONEncoder().encode(newValue) {
                UserDefaults.standard.set(data, forKey: key)
            }
        }
    }
}

// Use everywhere — zero boilerplate
class AppState {
    @Persisted("score",   default: 0)    var highScore: Int
    @Persisted("prefs",   default: Prefs()) var preferences: Prefs
    @Persisted("history", default: [])   var history: [String]
}
""")
        }
    }
}


private extension Double {
    var nonZero: Double? { self == 0 ? nil : self }
}

