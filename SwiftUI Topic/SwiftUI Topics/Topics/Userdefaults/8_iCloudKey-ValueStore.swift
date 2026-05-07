//
//
//  8_iCloudKey-ValueStore.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 8: iCloud Key-Value Store
struct UDiCloudKVSVisual: View {
    @State private var selectedDemo = 0
    let demos = ["NSUbiquitousKVS", "Limits & conflicts", "vs other options"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("iCloud key-value store", systemImage: "icloud.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: kvsView
                case 1: limitsView
                default: comparisonView
                }
            }
        }
    }

    var kvsView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                kvsFeatureCard("Sync", icon: "arrow.triangle.2.circlepath", color: .appPurple,
                                desc: "Auto-syncs across all devices signed in to same iCloud account")
                kvsFeatureCard("Simple", icon: "checkmark.circle.fill", color: Color(hex: "#0F766E"),
                                desc: "Same API as UserDefaults — set/get by key")
                kvsFeatureCard("Lightweight", icon: "feather", color: Color(hex: "#1D4ED8"),
                                desc: "For small preferences, not documents or large data")
            }

            codeBlock("""
// Setup — NSUbiquitousKeyValueStore
let icloudKV = NSUbiquitousKeyValueStore.default

// Write
icloudKV.set("Alice",  forKey: "username")
icloudKV.set(42,       forKey: "highScore")
icloudKV.set(true,     forKey: "isPro")
icloudKV.synchronize() // request immediate sync (best-effort)

// Read
let name  = icloudKV.string(forKey: "username")
let score = icloudKV.longLong(forKey: "highScore")
let pro   = icloudKV.bool(forKey: "isPro")

// Listen for remote changes (another device changed a value)
NotificationCenter.default.addObserver(
    forName: NSUbiquitousKeyValueStore.didChangeExternallyNotification,
    object: icloudKV,
    queue: .main
) { notification in
    // notification.userInfo[NSUbiquitousKeyValueStoreChangedKeysKey]
    // → array of changed key strings
    refreshUI()
}
""")

            HStack(spacing: 6) {
                Image(systemName: "info.circle.fill").foregroundStyle(Color.appPurple).font(.system(size: 11))
                Text("Must enable iCloud + Key-value storage capability in Xcode project settings.")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))
        }
    }

    var limitsView: some View {
        VStack(spacing: 8) {
            Text("Hard limits").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)
            ForEach([
                ("Max keys",        "1,024 keys per app",                                Color.animAmber),
                ("Max value size",  "1 MB per key",                                      Color.animAmber),
                ("Total quota",     "1 MB total across all keys",                        Color.animCoral),
                ("Data types",      "Same as UserDefaults: String, Int, Bool, Data, Array, Dict", Color.appPurple),
                ("Sync speed",      "Minutes to hours — not real-time",                  Color(hex: "#1D4ED8")),
            ], id: \.0) { name, val, color in
                HStack(spacing: 8) {
                    Text(name).font(.system(size: 10, weight: .semibold)).foregroundStyle(color).frame(width: 90)
                    Text(val).font(.system(size: 10)).foregroundStyle(.secondary)
                }
                .padding(7).background(color.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 7))
            }

            Divider()

            Text("Conflict resolution").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)
            codeBlock("""
// iCloud KVS uses server-wins for conflicts.
// The LAST write from any device wins.
// There's no merge — the local value is OVERWRITTEN
// when a remote change comes in.

// Strategy: timestamp-based
let serverScore = icloudKV.longLong(forKey: "score")
let serverTime  = icloudKV.double(forKey: "scoreTimestamp")
if serverTime > lastLocalUpdate {
    localScore = Int(serverScore)
}
""")
        }
    }

    var comparisonView: some View {
        VStack(spacing: 8) {
            Text("Which sync option to use").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)
            ForEach([
                ("iCloud KVS",       "Simple prefs (dark mode, username)",          "1MB limit, no merge, minutes delay",      Color.appPurple),
                ("SwiftData + CloudKit", "Rich structured data, documents",          "iOS 17+, complex, real sync",             Color(hex: "#1D4ED8")),
                ("CloudKit directly","Custom sync, conflict resolution",             "Most control, most code",                 Color(hex: "#0F766E")),
                ("iCloud Drive",     "User documents, file sync",                   "User-visible, UIDocumentBrowserVC",       Color(hex: "#B45309")),
            ], id: \.0) { name, use, tradeoff, color in
                VStack(alignment: .leading, spacing: 3) {
                    Text(name).font(.system(size: 10, weight: .semibold)).foregroundStyle(color)
                    Text("Use: \(use)").font(.system(size: 9)).foregroundStyle(.secondary)
                    Text("Trade-off: \(tradeoff)").font(.system(size: 9)).foregroundStyle(color)
                }
                .padding(7).background(color.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 7))
            }
        }
    }

    func kvsFeatureCard(_ title: String, icon: String, color: Color, desc: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 16)).foregroundStyle(color)
            Text(title).font(.system(size: 10, weight: .semibold)).foregroundStyle(color)
            Text(desc).font(.system(size: 8)).foregroundStyle(.secondary).multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity).padding(8).background(color.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 8))
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDiCloudKVSExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "NSUbiquitousKeyValueStore — iCloud sync")
            Text("NSUbiquitousKeyValueStore syncs small key-value data across all of a user's devices via iCloud. Same API as UserDefaults. Limited to 1MB total. Use for syncing user preferences, not documents or large structured data.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "Enable iCloud + Key-value storage in Xcode capabilities.", color: .appPurple)
                StepRow(number: 2, text: "NSUbiquitousKeyValueStore.default — the singleton store.", color: .appPurple)
                StepRow(number: 3, text: ".synchronize() — request sync. Not guaranteed immediate. Returns Bool success.", color: .appPurple)
                StepRow(number: 4, text: "didChangeExternallyNotification — fires when another device changes a value.", color: .appPurple)
                StepRow(number: 5, text: "1MB total quota, 1,024 key limit — strictly enforced. Exceeding causes data to stop syncing.", color: .appPurple)
            }

            CodeBlock(code: """
// App launch: start syncing
NSUbiquitousKeyValueStore.default.synchronize()

// Observe remote changes
.onReceive(
    NotificationCenter.default.publisher(for:
        NSUbiquitousKeyValueStore.didChangeExternallyNotification)
) { notification in
    guard let keys = notification.userInfo?[
        NSUbiquitousKeyValueStoreChangedKeysKey
    ] as? [String] else { return }

    for key in keys {
        switch key {
        case "theme":
            theme = NSUbiquitousKeyValueStore.default
                .string(forKey: "theme") ?? "system"
        default: break
        }
    }
}
""")
        }
    }
}

