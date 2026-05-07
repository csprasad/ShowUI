//
//
//  10_Migration&Versioning.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 10: Migration & Versioning
struct UDMigrationVisual: View {
    @State private var selectedDemo = 0
    @State private var migrationLog: [MigStep] = []
    @State private var hasMigrated  = false
    @State private var schemaVersion = 1

    struct MigStep: Identifiable {
        let id = UUID(); let text: String; let kind: Kind
        enum Kind { case check, run, success, skip }
        var icon: String { switch kind { case .check: "magnifyingglass"; case .run: "arrow.triangle.2.circlepath"; case .success: "checkmark.circle.fill"; case .skip: "forward.fill" } }
        var color: Color { switch kind { case .check: .appPurple; case .run: Color(hex: "#B45309"); case .success: .formGreen; case .skip: .secondary } }
    }

    let demos = ["Schema versioning", "Run migration", "First launch"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Migration & versioning", systemImage: "arrow.triangle.2.circlepath.circle.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: versioningView
                case 1: migrationRunView
                default: firstLaunchView
                }
            }
        }
    }

    var versioningView: some View {
        VStack(spacing: 8) {
            Text("Track schema version to know which migrations to run").font(.system(size: 11)).foregroundStyle(.secondary)

            let versions: [(Int, String, [String])] = [
                (1, "Initial release", ["username: String", "isDark: Bool"]),
                (2, "Added theme", ["username: String", "isDark: Bool → deprecated", "theme: String (new)"]),
                (3, "Added pro & sync", ["username: String", "theme: String", "isPro: Bool (new)", "lastSync: Date (new)"]),
            ]

            ForEach(versions, id: \.0) { ver, label, fields in
                VStack(alignment: .leading, spacing: 5) {
                    HStack(spacing: 8) {
                        ZStack {
                            Circle().fill(Color.appPurple).frame(width: 22, height: 22)
                            Text("v\(ver)").font(.system(size: 10, weight: .bold)).foregroundStyle(.white)
                        }
                        Text(label).font(.system(size: 11, weight: .semibold))
                        Spacer()
                    }
                    HStack(spacing: 4) {
                        ForEach(fields, id: \.self) { field in
                            Text(field).font(.system(size: 8, design: .monospaced))
                                .foregroundStyle(field.contains("(new)") ? Color.appPurple : field.contains("deprecated") ? Color.animAmber : .secondary)
                                .padding(.horizontal, 5).padding(.vertical, 2)
                                .background(field.contains("(new)") ? Color.appPurpleLight : Color(.systemFill))
                                .clipShape(Capsule())
                        }
                    }
                }
                .padding(8).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))
            }

            codeBlock("""
let schemaVersion = UserDefaults.standard
    .integer(forKey: "schemaVersion")
// 0 = never set = first launch or pre-versioning app
""")
        }
    }

    var migrationRunView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Stepper("Schema: v\(schemaVersion)", value: $schemaVersion, in: 1...3)
                    .font(.system(size: 12))
                Button("Run migrations") { runMigration() }
                    .font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                    .padding(.horizontal, 12).padding(.vertical, 7)
                    .background(Color.appPurple).clipShape(RoundedRectangle(cornerRadius: 8))
                    .buttonStyle(PressableButtonStyle())
            }

            VStack(alignment: .leading, spacing: 4) {
                ForEach(migrationLog) { step in
                    HStack(spacing: 6) {
                        Image(systemName: step.icon).font(.system(size: 10)).foregroundStyle(step.color)
                        Text(step.text).font(.system(size: 10)).foregroundStyle(.secondary)
                    }
                }
                if migrationLog.isEmpty { Text("(set schema version and run)").font(.system(size: 10)).foregroundStyle(Color(.systemGray4)) }
            }
            .frame(maxWidth: .infinity, minHeight: 60, alignment: .topLeading)
            .padding(8).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))

            codeBlock("""
func runMigrations() {
    let current = UserDefaults.standard.integer(forKey: "schemaVersion")
    let latest  = 3

    if current < 1 {
        migrateV0toV1()  // rename keys, set defaults
    }
    if current < 2 {
        migrateV1toV2()  // isDark → theme
    }
    if current < 3 {
        migrateV2toV3()  // add isPro, lastSync
    }
    UserDefaults.standard.set(latest, forKey: "schemaVersion")
}
""")
        }
    }

    var firstLaunchView: some View {
        VStack(spacing: 8) {
            codeBlock("""
// First launch detection + defaults registration
class AppLaunchManager {
    static let hasLaunchedKey = "hasLaunchedBefore"

    static var isFirstLaunch: Bool {
        !UserDefaults.standard.bool(forKey: hasLaunchedKey)
    }

    static func markLaunched() {
        UserDefaults.standard.set(true, forKey: hasLaunchedKey)
    }

    // Call in App.init()
    static func setup() {
        // Register factory defaults (only used if key not present)
        UserDefaults.standard.register(defaults: [
            "theme":         "system",
            "fontSize":      16,
            "notifications": true,
            "schemaVersion": 3,   // NEW installs start at current
        ])

        if isFirstLaunch {
            performFirstLaunchSetup()
            markLaunched()
        } else {
            runMigrations()       // existing users — migrate
        }
    }
}
""")

            HStack(spacing: 6) {
                Image(systemName: "lightbulb.fill").foregroundStyle(Color.appPurple).font(.system(size: 11))
                Text("New installs: register defaults with latest schemaVersion to skip all migrations. Existing users: run migrations in order.")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))
        }
    }

    func runMigration() {
        migrationLog = []
        let current = schemaVersion
        var steps: [MigStep] = []
        steps.append(MigStep(text: "Checking current schema (v\(current))", kind: .check))
        if current < 2 {
            steps.append(MigStep(text: "v1→v2: migrate isDark → theme", kind: .run))
            steps.append(MigStep(text: "isDark removed, theme set to system/dark", kind: .success))
        } else {
            steps.append(MigStep(text: "v1→v2: already done, skipping", kind: .skip))
        }
        if current < 3 {
            steps.append(MigStep(text: "v2→v3: add isPro=false, lastSync=now", kind: .run))
            steps.append(MigStep(text: "isPro and lastSync defaults written", kind: .success))
        } else {
            steps.append(MigStep(text: "v2→v3: already done, skipping", kind: .skip))
        }
        steps.append(MigStep(text: "schemaVersion set to 3 ✓", kind: .success))
        for (i, step) in steps.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(i) * 0.3) {
                withAnimation { migrationLog.append(step) }
            }
        }
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDMigrationExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Migration and schema versioning")
            Text("As your app evolves, stored keys change — renamed, removed, or restructured. Without migration, users upgrading lose data or hit decode errors. A schema version integer in UserDefaults tracks which migrations have been run.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "Store schemaVersion: Int in UserDefaults. Start at 1. Increment with every data change.", color: .appPurple)
                StepRow(number: 2, text: "On launch: compare stored version to current. Run migrations in order for each version gap.", color: .appPurple)
                StepRow(number: 3, text: "New installs: register(defaults:) with schemaVersion = latest — skips all migrations.", color: .appPurple)
                StepRow(number: 4, text: "Each migration is idempotent — safe to run twice (check before mutating).", color: .appPurple)
                StepRow(number: 5, text: "After all migrations: set schemaVersion = latest. This gate means migrations run exactly once.", color: .appPurple)
            }

            CodeBlock(code: """
// Migration runner
func migrate() {
    let stored = UserDefaults.standard.integer(forKey: "schemaVersion")

    if stored < 1 { v0ToV1() }
    if stored < 2 { v1ToV2() }
    if stored < 3 { v2ToV3() }

    UserDefaults.standard.set(3, forKey: "schemaVersion")
}

func v1ToV2() {
    // Rename key
    let old = UserDefaults.standard.bool(forKey: "isDark")
    UserDefaults.standard.set(old ? "dark" : "system", forKey: "theme")
    UserDefaults.standard.removeObject(forKey: "isDark")
}

// Call in App.init()
@main struct MyApp: App {
    init() { migrate() }
}
""")
        }
    }
}
