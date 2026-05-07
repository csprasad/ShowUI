//
//
//  9_@SceneStorage&StateRestore.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 9: @SceneStorage & State Restore
struct UDSceneStorageVisual: View {
    @State private var selectedDemo = 0

    // Real @SceneStorage — persists per scene
    @SceneStorage("scene_draft")    var draft     = ""
    @SceneStorage("scene_tab")      var activeTab = 0
    @SceneStorage("scene_position") var position  = 0.0

    let demos = ["@SceneStorage live", "vs @AppStorage", "Supported types"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("@SceneStorage & state restore", systemImage: "rectangle.on.rectangle.angled.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: sceneStorageLiveView
                case 1: comparisonView
                default: supportedTypesView
                }
            }
        }
    }

    var sceneStorageLiveView: some View {
        VStack(spacing: 10) {
            HStack(spacing: 6) {
                Image(systemName: "info.circle.fill").foregroundStyle(Color.appPurple).font(.system(size: 11))
                Text("@SceneStorage restores per-scene state after force-quit. Try force-quitting and relaunching the app.")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))

            // Draft text — actually uses @SceneStorage
            VStack(alignment: .leading, spacing: 5) {
                Text("Draft message (@SceneStorage)").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)
                TextEditor(text: $draft)
                    .frame(height: 70).font(.system(size: 13))
                    .padding(6).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))
                Text("\(draft.count) chars — automatically restored after force-quit")
                    .font(.system(size: 9, design: .monospaced)).foregroundStyle(.secondary)
            }

            // Tab selection
            VStack(alignment: .leading, spacing: 5) {
                Text("Active tab (@SceneStorage)").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)
                Picker("Tab", selection: $activeTab) {
                    Text("Feed").tag(0); Text("Search").tag(1); Text("Profile").tag(2)
                }
                .pickerStyle(.segmented)
            }

            // Scroll position
            VStack(alignment: .leading, spacing: 5) {
                HStack(spacing: 8) {
                    Text("Scroll pos:").font(.system(size: 12)).foregroundStyle(.secondary).frame(width: 72)
                    Slider(value: $position, in: 0...1000, step: 10).tint(.appPurple)
                    Text("\(Int(position))").font(.system(size: 11, design: .monospaced)).foregroundStyle(Color.appPurple).frame(width: 40)
                }
            }
        }
    }

    var comparisonView: some View {
        VStack(spacing: 8) {
            compRow("@AppStorage",   color: Color(hex: "#1D4ED8"),
                    scope: "Whole app — shared across all windows/scenes",
                    lifetime: "Persists indefinitely until removed",
                    useFor: "User preferences, settings, feature flags")
            compRow("@SceneStorage", color: .appPurple,
                    scope: "Per scene/window — each scene has its own value",
                    lifetime: "Cleared when scene is destroyed",
                    useFor: "Draft text, scroll position, selected tab, search query")
            compRow("@State",        color: Color(hex: "#0F766E"),
                    scope: "Per view instance — lost on navigation away",
                    lifetime: "Cleared when view is removed from hierarchy",
                    useFor: "Transient UI state: animation triggers, sheet presentation")

            codeBlock("""
// The trio in practice
struct ArticleView: View {
    @AppStorage("fontSize")       var fontSize = 16.0  // all articles use this
    @SceneStorage("articleScroll") var scroll  = 0.0   // per-window scroll position
    @State private var isSharing = false               // transient sheet flag
}
""")
        }
    }

    var supportedTypesView: some View {
        VStack(spacing: 8) {
            Text("@SceneStorage supported types").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)
            ForEach([
                ("Bool",   "Direct"),
                ("Int",    "Direct"),
                ("Double", "Direct"),
                ("String", "Direct"),
                ("URL",    "Direct"),
                ("Data",   "Direct — for Codable structs: encode to Data first"),
                ("RawRepresentable<String or Int>", "Enums and custom types — same pattern as @AppStorage"),
            ], id: \.0) { type, note in
                HStack(spacing: 8) {
                    Text(type).font(.system(size: 10, weight: .semibold, design: .monospaced)).foregroundStyle(Color.appPurple).frame(width: 120)
                    Text(note).font(.system(size: 10)).foregroundStyle(.secondary)
                }
                .padding(6).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 6))
            }

            codeBlock("""
// Codable via Data + RawRepresentable
@SceneStorage("editorState") var editorState = EditorState()

// where EditorState: Codable & RawRepresentable {
//   init?(rawValue: String) { decode from JSON string }
//   var rawValue: String { encode to JSON string }
// }
""")
        }
    }

    func compRow(_ title: String, color: Color, scope: String, lifetime: String, useFor: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(color)
            Text("Scope: \(scope)").font(.system(size: 9)).foregroundStyle(.secondary)
            Text("Lifetime: \(lifetime)").font(.system(size: 9)).foregroundStyle(.secondary)
            Text("Use for: \(useFor)").font(.system(size: 9)).foregroundStyle(color)
        }
        .padding(8).background(color.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 8))
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDSceneStorageExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "@SceneStorage — per-scene state restoration")
            Text("@SceneStorage binds to per-scene state that iOS restores when a scene reactivates after the app was killed. Unlike @AppStorage it's scoped to one window/scene — each scene gets its own independent value.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "@SceneStorage(\"key\") var x = default — per-scene storage, restored on scene activation.", color: .appPurple)
                StepRow(number: 2, text: "Different from @AppStorage — each window/scene has its own independent value.", color: .appPurple)
                StepRow(number: 3, text: "Cleared when the scene is explicitly destroyed (user swipes away from app switcher).", color: .appPurple)
                StepRow(number: 4, text: "Supported types: Bool, Int, Double, String, URL, Data, RawRepresentable.", color: .appPurple)
                StepRow(number: 5, text: "Use for: draft text, scroll position, selected tab, search state — anything the user would expect to return to.", color: .appPurple)
            }

            CalloutBox(style: .success, title: "Perfect for draft preservation", contentBody: "@SceneStorage(\"draft\") var draft = \"\" is the easiest way to save a text draft. When the user backgrounds the app, edits the draft, then the OS kills the app, on return they'll find their draft exactly where they left it — with one line of code.")

            CodeBlock(code: """
struct ComposeView: View {
    @SceneStorage("composeDraft") var draft  = ""
    @SceneStorage("composeTab")   var tab    = 0
    @SceneStorage("scrollOffset") var offset = 0.0

    var body: some View {
        VStack {
            TabView(selection: $tab) { ... }  // tab restored
            TextEditor(text: $draft)          // draft restored
        }
    }
}

// Multi-window (iPadOS) — each window scene
// gets its OWN @SceneStorage values independently
// @AppStorage("sameKey") — same value in all windows
// @SceneStorage("sameKey") — different per window ✓
""")
        }
    }
}
