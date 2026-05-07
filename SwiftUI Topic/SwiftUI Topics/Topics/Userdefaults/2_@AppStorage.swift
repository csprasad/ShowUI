//
//
//  2_@AppStorage.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 2: @AppStorage Deep Dive
struct UDAppStorageVisual: View {
    @State private var selectedDemo = 0

    // Real @AppStorage bindings — values actually persist
    @AppStorage("as_username")      var username    = "Guest"
    @AppStorage("as_theme")         var isDark      = false
    @AppStorage("as_fontSize")      var fontSize    = 16.0
    @AppStorage("as_accentIndex")   var accentIndex = 0
    @AppStorage("as_launchCount")   var launchCount = 0
    @AppStorage("as_sortOrder")     var sortOrder   = "name"
    @AppStorage("as_notificationsOn") var notificationsOn = true

    let demos = ["Live @AppStorage", "Custom types", "Limitations"]
    let accents: [Color] = [.appPurple, Color(hex: "#1D4ED8"), Color(hex: "#0F766E"), Color(hex: "#B45309")]
    let accentNames = ["Purple", "Blue", "Teal", "Amber"]

    var currentAccent: Color { accents[min(accentIndex, accents.count - 1)] }

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("@AppStorage deep dive", systemImage: "at.badge.plus")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: liveAppStorageView
                case 1: customTypesView
                default: limitationsView
                }
            }
        }
    }

    var liveAppStorageView: some View {
        VStack(spacing: 10) {
            // These values ACTUALLY persist via @AppStorage
            HStack(spacing: 6) {
                Image(systemName: "info.circle.fill").foregroundStyle(Color.appPurple).font(.system(size: 11))
                Text("All changes below survive app restarts — backed by UserDefaults.standard")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))

            HStack(spacing: 8) {
                Text("Username:").font(.system(size: 12)).foregroundStyle(.secondary).frame(width: 76)
                TextField("Name", text: $username)
                    .textFieldStyle(.roundedBorder).font(.system(size: 13))
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
            }

            HStack(spacing: 8) {
                Text("Font size:").font(.system(size: 12)).foregroundStyle(.secondary).frame(width: 76)
                Slider(value: $fontSize, in: 12...28, step: 1).tint(currentAccent)
                Text("\(Int(fontSize))pt").font(.system(size: 11, design: .monospaced)).foregroundStyle(currentAccent).frame(width: 30)
            }

            HStack(spacing: 8) {
                Text("Accent:").font(.system(size: 12)).foregroundStyle(.secondary).frame(width: 76)
                HStack(spacing: 6) {
                    ForEach(accents.indices, id: \.self) { i in
                        Button { withAnimation { accentIndex = i } } label: {
                            Circle().fill(accents[i]).frame(width: 24, height: 24)
                                .overlay(Circle().stroke(.white, lineWidth: accentIndex == i ? 2.5 : 0))
                        }.buttonStyle(PressableButtonStyle())
                    }
                }
            }

            VStack(spacing: 6) {
                Toggle("Dark mode",      isOn: $isDark).tint(currentAccent).font(.system(size: 13))
                Toggle("Notifications",  isOn: $notificationsOn).tint(currentAccent).font(.system(size: 13))
            }

            // Live preview using the stored values
            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 8) {
                    Image(systemName: "person.circle.fill").font(.system(size: 20)).foregroundStyle(currentAccent)
                    Text("Hello, \(username)!")
                        .font(.system(size: fontSize))
                        .foregroundStyle(currentAccent)
                        .animation(.spring(response: 0.2), value: fontSize)
                        .contentTransition(.interpolate)
                    Spacer()
                    Button("Count launch") {
                        withAnimation { launchCount += 1 }
                    }
                    .font(.system(size: 11, weight: .semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 10).padding(.vertical, 5)
                    .background(currentAccent).clipShape(Capsule())
                    .buttonStyle(PressableButtonStyle())
                }
                Text("Launches: \(launchCount)   Sort: \(sortOrder)")
                    .font(.system(size: 10, design: .monospaced)).foregroundStyle(.secondary)
            }
            .padding(10).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 10))
        }
    }

    var customTypesView: some View {
        VStack(spacing: 8) {
            codeBlock("""
// Enum — must be RawRepresentable + String
enum SortOrder: String, CaseIterable {
    case name, date, priority
}
@AppStorage("sortOrder") var sort = SortOrder.name
// Stored as raw value string: "name", "date", "priority"
sort = .date  // writes "date" to UserDefaults

// Codable struct — via RawRepresentable
struct AppSettings: Codable {
    var theme:  String = "system"
    var badges: Bool   = true
    var limit:  Int    = 50
}

extension AppSettings: RawRepresentable {
    init?(rawValue: String) {
        guard let d = rawValue.data(using: .utf8),
              let v = try? JSONDecoder().decode(Self.self, from: d)
        else { return nil }
        self = v
    }
    var rawValue: String {
        (try? String(data: JSONEncoder().encode(self),
                     encoding: .utf8)) ?? "{}"
    }
}

@AppStorage("settings") var settings = AppSettings()
settings.theme = "dark"  // auto-JSON-encoded to UserDefaults
""")

            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill").foregroundStyle(Color.appPurple).font(.system(size: 11))
                Text("Any RawRepresentable type works with @AppStorage — the raw value must be String or Int.")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))
        }
    }

    var limitationsView: some View {
        VStack(spacing: 8) {
            limitRow(ok: false, title: "Cannot use custom suite with @AppStorage",
                     fix: "Use @AppStorage(\"key\", store: UserDefaults(suiteName: \"group…\")) — suite parameter available!")
            limitRow(ok: true,  title: "@AppStorage(\"key\", store: myCustomSuite) ← correct syntax")
            limitRow(ok: false, title: "Optional values not directly supported",
                     fix: "Wrap with @AppStorage defaulting to a sentinel: var x = \"\" and treat \"\" as nil")
            limitRow(ok: false, title: "No iCloud sync",
                     fix: "Use NSUbiquitousKeyValueStore for cross-device sync, or SwiftData with CloudKit")
            limitRow(ok: false, title: "Large objects (images, blobs) are slow",
                     fix: "Store in file system (FileManager), only keep the path/filename in UserDefaults")
            limitRow(ok: false, title: "Mutable collection updates don't trigger re-render",
                     fix: "Replace the whole value: var arr = appStorage; arr.append(x); appStorage = arr")

            codeBlock("""
// Custom store
@AppStorage("widgetData",
    store: UserDefaults(suiteName: "group.com.app"))
var widgetData = false

// onChange — react to AppStorage changes
.onChange(of: isDark) { _, newValue in
    applyColorScheme(newValue ? .dark : .light)
}
""")
        }
    }

    func limitRow(ok: Bool, title: String, fix: String? = nil) -> some View {
        VStack(alignment: .leading, spacing: 3) {
            HStack(spacing: 6) {
                Image(systemName: ok ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .font(.system(size: 12)).foregroundStyle(ok ? Color.formGreen : Color.animCoral)
                Text(title).font(.system(size: 11, weight: ok ? .regular : .semibold))
                    .foregroundStyle(ok ? .primary : .primary)
            }
            if let fix, !ok {
                Text("→ \(fix)").font(.system(size: 10)).foregroundStyle(Color.appPurple)
                    .padding(.leading, 20)
            }
        }
        .padding(8).background(ok ? Color(hex: "#E1F5EE") : Color(.systemFill))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDAppStorageExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "@AppStorage — SwiftUI's UserDefaults binding")
            Text("@AppStorage is a property wrapper that binds a SwiftUI view directly to a UserDefaults value. The view re-renders whenever the value changes from any source. It supports all UserDefaults-native types plus any RawRepresentable type.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "@AppStorage(\"key\") var x = default — view binds to key in UserDefaults.standard.", color: .appPurple)
                StepRow(number: 2, text: "@AppStorage(\"key\", store: customSuite) — use any UserDefaults suite.", color: .appPurple)
                StepRow(number: 3, text: "Default value — only used when key doesn't exist yet. Never overrides a persisted value.", color: .appPurple)
                StepRow(number: 4, text: "RawRepresentable types (enums, custom structs) work by encoding to their rawValue.", color: .appPurple)
                StepRow(number: 5, text: ".onChange(of: storedValue) { } — react to AppStorage changes for side effects.", color: .appPurple)
                StepRow(number: 6, text: "Multiple views with the same key stay in sync — all re-render when any one writes.", color: .appPurple)
            }

            CalloutBox(style: .info, title: "Multiple views sharing one key", contentBody: "Any number of views can declare @AppStorage(\"sameKey\"). They all observe the same UserDefaults entry. When one view writes, ALL views with that key re-render. This is how settings changes propagate app-wide without a singleton.")

            CodeBlock(code: """
// Basic usage
@AppStorage("isDarkMode") var isDark = false
@AppStorage("username")   var name   = ""
@AppStorage("score")      var score  = 0

// Custom suite (App Groups / extensions)
@AppStorage("feature",
    store: UserDefaults(suiteName: "group.com.app"))
var featureOn = false

// Enum (RawRepresentable<String>)
enum Theme: String { case system, light, dark }
@AppStorage("theme") var theme = Theme.system
theme = .dark  // writes "dark"

// Codable struct (RawRepresentable conformance)
@AppStorage("prefs") var prefs = AppPreferences()
prefs.fontSize = 18   // DON'T do this — won't trigger save
prefs = AppPreferences(fontSize: 18, ...)  // DO: replace whole value
""")
        }
    }
}

// MARK: - Shared helpers (private, used across lessons in this file)

func tabBar(_ demos: [String], _ selectedDemo: Binding<Int>) -> some View {
    HStack(spacing: 8) {
        ForEach(demos.indices, id: \.self) { i in
            Button {
                withAnimation(.spring(response: 0.3)) { selectedDemo.wrappedValue = i }
            } label: {
                Text(demos[i])
                    .font(.system(size: 11, weight: selectedDemo.wrappedValue == i ? .semibold : .regular))
                    .foregroundStyle(selectedDemo.wrappedValue == i ? Color.appPurple : .secondary)
                    .frame(maxWidth: .infinity).padding(.vertical, 7)
                    .background(selectedDemo.wrappedValue == i ? Color.appPurpleLight : Color(.systemFill))
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(PressableButtonStyle())
        }
    }
}

extension View {
    func udActionButton(_ color: Color) -> some View {
        self.font(.system(size: 11, weight: .semibold)).foregroundStyle(.white)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(color).clipShape(RoundedRectangle(cornerRadius: 7))
            .buttonStyle(PressableButtonStyle())
    }
}
