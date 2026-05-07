//
//
//  7_AppGroups&Sharing.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 7: App Groups & Sharing
struct UDAppGroupsVisual: View {
    @State private var selectedDemo = 0
    let demos = ["App Groups setup", "Shared UserDefaults", "Shared FileManager"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("App Groups & sharing", systemImage: "rectangle.stack.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: setupView
                case 1: sharedUDView
                default: sharedFMView
                }
            }
        }
    }

    var setupView: some View {
        VStack(spacing: 8) {
            Text("How App Groups work").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)

            // Diagram
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    appNode("Main App", icon: "app.fill",              color: .appPurple)
                    Image(systemName: "arrow.left.arrow.right").font(.system(size: 12)).foregroundStyle(.secondary)
                    appNode("Widget",   icon: "rectangle.grid.2x2",    color: Color(hex: "#1D4ED8"))
                }
                HStack(spacing: 8) {
                    appNode("Keyboard Ext", icon: "keyboard.fill",     color: Color(hex: "#0F766E"))
                    Image(systemName: "arrow.left.arrow.right").font(.system(size: 12)).foregroundStyle(.secondary)
                    appNode("Share Ext",   icon: "square.and.arrow.up", color: Color(hex: "#B45309"))
                }
                // Shared container
                sharedBox("group.com.myapp.shared", icon: "externaldrive.badge.share")
            }

            ForEach([
                ("Step 1", "Xcode → Target → Signing & Capabilities → + App Groups"),
                ("Step 2", "Add identifier: group.com.yourapp.shared"),
                ("Step 3", "Repeat for ALL targets that need access (Widget, Extension)"),
                ("Step 4", "Both targets must have the same group ID in their entitlements"),
            ], id: \.0) { step, desc in
                HStack(spacing: 8) {
                    Text(step).font(.system(size: 10, weight: .semibold)).foregroundStyle(Color.appPurple).frame(width: 42)
                    Text(desc).font(.system(size: 10)).foregroundStyle(.secondary)
                }
                .padding(7).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 7))
            }
        }
    }

    var sharedUDView: some View {
        VStack(spacing: 8) {
            codeBlock("""
// Shared UserDefaults — same group identifier in all targets
let sharedUD = UserDefaults(
    suiteName: "group.com.myapp.shared"
)

// Main app writes
sharedUD?.set("Alice", forKey: "currentUser")
sharedUD?.set(142, forKey: "stepCount")
sharedUD?.synchronize()  // optional — forces sync to disk

// Widget / Extension reads (same code, same group ID)
let user  = sharedUD?.string(forKey: "currentUser")
let steps = sharedUD?.integer(forKey: "stepCount")

// @AppStorage with shared suite
@AppStorage("stepCount",
    store: UserDefaults(suiteName: "group.com.myapp.shared"))
var stepCount: Int = 0

// WidgetKit: read shared UD in widget's Provider
struct Provider: TimelineProvider {
    let shared = UserDefaults(suiteName: "group.com.myapp.shared")

    func getTimeline(in context: Context, completion: ...) {
        let steps = shared?.integer(forKey: "stepCount") ?? 0
        // build timeline entries with steps
    }
}
""")

            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill").foregroundStyle(Color.appPurple).font(.system(size: 11))
                Text("Widget data passed via shared UserDefaults — main app writes, WidgetKit reads in Provider.")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))
        }
    }

    var sharedFMView: some View {
        VStack(spacing: 8) {
            codeBlock("""
// Shared container directory (for files)
func sharedContainerURL() -> URL? {
    FileManager.default.containerURL(
        forSecurityApplicationGroupIdentifier:
            "group.com.myapp.shared"
    )
}

// Write from main app
let dir  = sharedContainerURL()!
let url  = dir.appendingPathComponent("shared.json")
try JSONEncoder().encode(sharedData).write(
    to: url, options: .atomic
)

// Read from extension (same code)
let url  = sharedContainerURL()!
    .appendingPathComponent("shared.json")
let data = try Data(contentsOf: url)
let obj  = try JSONDecoder().decode(SharedModel.self, from: data)
""")

            ForEach([
                ("Container URL",   "FileManager.containerURL(forSecurityApplicationGroupIdentifier:)"),
                ("Shared UD",       "UserDefaults(suiteName: \"group.…\")"),
                ("Shared Keychain", "kSecAttrAccessGroup: \"group.com.myapp.shared\""),
            ], id: \.0) { label, code in
                HStack(spacing: 8) {
                    Text(label).font(.system(size: 10, weight: .semibold)).foregroundStyle(Color.appPurple).frame(width: 90)
                    Text(code).font(.system(size: 8, design: .monospaced)).foregroundStyle(.secondary)
                }
                .padding(7).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 7))
            }
        }
    }

    func appNode(_ title: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 16)).foregroundStyle(color)
            Text(title).font(.system(size: 9, weight: .semibold)).foregroundStyle(color)
        }
        .frame(maxWidth: .infinity).padding(8).background(color.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 8))
    }

    func sharedBox(_ id: String, icon: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: icon).font(.system(size: 14)).foregroundStyle(Color.appPurple)
            Text(id).font(.system(size: 9, design: .monospaced)).foregroundStyle(Color.appPurple)
            Text("shared container").font(.system(size: 9)).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity).padding(8)
        .background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.appPurple.opacity(0.3), lineWidth: 1))
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDAppGroupsExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "App Groups — sharing between targets")
            Text("App Groups create a shared container accessible by the main app, widgets, keyboard extensions, and share extensions from the same development team. Both UserDefaults and FileManager have APIs to use the shared container.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "Enable App Groups capability in all targets (main app + every extension that needs access).", color: .appPurple)
                StepRow(number: 2, text: "Use the same group identifier: group.com.yourapp.shared — must match exactly.", color: .appPurple)
                StepRow(number: 3, text: "UserDefaults(suiteName: \"group.com.yourapp.shared\") — shared key-value store.", color: .appPurple)
                StepRow(number: 4, text: "FileManager.containerURL(forSecurityApplicationGroupIdentifier:) — shared file directory.", color: .appPurple)
                StepRow(number: 5, text: "Widgets (WidgetKit) must read from shared container — they have their own process.", color: .appPurple)
            }

            CodeBlock(code: """
// Shared utilities — use in ALL targets
enum SharedStore {
    static let groupID  = "group.com.myapp.shared"
    static var defaults: UserDefaults? {
        UserDefaults(suiteName: groupID)
    }
    static var containerURL: URL? {
        FileManager.default.containerURL(
            forSecurityApplicationGroupIdentifier: groupID
        )
    }
}

// Write (main app)
SharedStore.defaults?.set(42, forKey: "score")

// Read (Widget Provider)
let score = SharedStore.defaults?.integer(forKey: "score") ?? 0
""")
        }
    }
}
