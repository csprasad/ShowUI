//
//
//  1_UDFundamentals.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

//#Preview {
//    UDFundamentalsVisual()
//}

// MARK: - LESSON 1: UserDefaults Fundamentals

struct UDFundamentalsVisual: View {
    @State private var selectedDemo = 0
    // Real UserDefaults (standard suite) for live demos
    @State private var storedString = UserDefaults.standard.string(forKey: "ud_demo_string") ?? ""
    @State private var storedInt    = UserDefaults.standard.integer(forKey: "ud_demo_int")
    @State private var storedBool   = UserDefaults.standard.bool(forKey: "ud_demo_bool")
    @State private var storedDouble = UserDefaults.standard.double(forKey: "ud_demo_double")
    @State private var readLog: [String] = []
    @State private var writeLog: [String] = []

    let demos = ["Supported types", "Read & write live", "Standard vs suite"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("UserDefaults fundamentals", systemImage: "tray.and.arrow.down.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: typesView()
                case 1: readWriteView
                default: suitesView
                }
            }
        }
    }
    
    // MARK: Read / write live
    var readWriteView: some View {
        VStack(spacing: 10) {
            // String
            HStack(spacing: 8) {
                TextField("String value…", text: $storedString)
                    .textFieldStyle(.roundedBorder).font(.system(size: 13))
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                Button("Set") {
                    UserDefaults.standard.set(storedString, forKey: "ud_demo_string")
                    log("set(\"\(storedString)\", forKey: \"ud_demo_string\")", to: &writeLog)
                }
                .udActionButton(.appPurple)
                Button("Get") {
                    let v = UserDefaults.standard.string(forKey: "ud_demo_string") ?? "(nil)"
                    log("→ string = \"\(v)\"", to: &readLog)
                }
                .udActionButton(Color(hex: "#0F766E"))
            }
            // Int
            HStack(spacing: 8) {
                Stepper("Int: \(storedInt)", value: $storedInt, in: 0...99)
                    .font(.system(size: 12))
                Button("Set") {
                    UserDefaults.standard.set(storedInt, forKey: "ud_demo_int")
                    log("set(\(storedInt), forKey: \"ud_demo_int\")", to: &writeLog)
                }
                .udActionButton(.appPurple)
                Button("Get") {
                    let v = UserDefaults.standard.integer(forKey: "ud_demo_int")
                    log("→ integer = \(v)", to: &readLog)
                }
                .udActionButton(Color(hex: "#0F766E"))
            }
            // Bool
            HStack(spacing: 8) {
                Toggle("Bool: \(storedBool ? "true" : "false")", isOn: $storedBool)
                    .tint(.appPurple).font(.system(size: 12))
                Button("Set") {
                    UserDefaults.standard.set(storedBool, forKey: "ud_demo_bool")
                    log("set(\(storedBool), forKey: \"ud_demo_bool\")", to: &writeLog)
                }
                .udActionButton(.appPurple)
            }
            // Delete
            Button("removeObject(forKey: \"ud_demo_string\")") {
                UserDefaults.standard.removeObject(forKey: "ud_demo_string")
                storedString = ""
                log("removeObject(forKey: \"ud_demo_string\")", to: &writeLog)
            }
            .font(.system(size: 11)).foregroundStyle(Color.animCoral)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(Color(hex: "#FCEBEB")).clipShape(Capsule())
            .buttonStyle(PressableButtonStyle())

            // Logs
            HStack(spacing: 8) {
                miniLog("Writes", entries: writeLog, color: .appPurple)
                miniLog("Reads",  entries: readLog,  color: Color(hex: "#0F766E"))
            }
        }
    }

    // MARK: Suites
    var suitesView: some View {
        VStack(spacing: 8) {
            suiteCard(
                icon: "house.fill",
                title: "UserDefaults.standard",
                color: .appPurple,
                desc: "The app's default store. Persisted in <AppName>.plist in the Library/Preferences directory.",
                code: "UserDefaults.standard.set(42, forKey: \"key\")\nUserDefaults.standard.integer(forKey: \"key\")"
            )
            suiteCard(
                icon: "app.dashed",
                title: "Custom suite (suiteName:)",
                color: Color(hex: "#1D4ED8"),
                desc: "Named store — isolated from standard. Use for extensions, frameworks, or logical grouping.",
                code: "let suite = UserDefaults(suiteName: \"com.app.prefs\")\nsuite?.set(\"value\", forKey: \"key\")"
            )
            suiteCard(
                icon: "rectangle.stack.fill",
                title: "App Group suite",
                color: Color(hex: "#0F766E"),
                desc: "Shared between app and extensions (Widget, Today, Action). Must use the group identifier from entitlements.",
                code: "let shared = UserDefaults(\n    suiteName: \"group.com.myapp.shared\"\n)\nshared?.set(true, forKey: \"isPro\")"
            )

            HStack(spacing: 6) {
                Image(systemName: "exclamationmark.triangle.fill").font(.system(size: 11)).foregroundStyle(Color.animAmber)
                Text("UserDefaults is NOT encrypted. Never store tokens, passwords, or sensitive data here — use Keychain.")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(8).background(Color(hex: "#FAEEDA")).clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}

// MARK: Types grid
private struct typesView: View {
    var body: some View {
        VStack(spacing: 8) {
            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach([
                    ("Bool",    "bool(forKey:)",    "set(bool:forKey:)",    Color.appPurple),
                    ("Int",     "integer(forKey:)", "set(int:forKey:)",     Color(hex: "#1D4ED8")),
                    ("Double",  "double(forKey:)",  "set(double:forKey:)",  Color(hex: "#0F766E")),
                    ("Float",   "float(forKey:)",   "set(float:forKey:)",   Color(hex: "#B45309")),
                    ("String",  "string(forKey:)",  "set(str:forKey:)",     Color(hex: "#7C3AED")),
                    ("Data",    "data(forKey:)",    "set(data:forKey:)",    Color(hex: "#C2410C")),
                    ("URL",     "url(forKey:)",     "set(url:forKey:)",     Color(hex: "#0369A1")),
                    ("[Any]",   "array(forKey:)",   "set(arr:forKey:)",     Color(hex: "#4D7C0F")),
                ], id: \.0) { type, getter, setter, color in
                    typeCard(type, getter: getter, setter: setter, color: color)
                }
            }
            
            HStack(spacing: 6) {
                Image(systemName: "info.circle.fill").font(.system(size: 12)).foregroundStyle(Color.appPurple)
                Text("nil means 'not set' — use optional getters: object(forKey:) returns Any?")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }
}




private func typeCard(_ type: String, getter: String, setter: String, color: Color) -> some View {
    VStack(alignment: .leading, spacing: 3) {
        Text(type).font(.system(size: 12, weight: .bold)).foregroundStyle(color)
        Text(getter).font(.system(size: 7, design: .monospaced)).foregroundStyle(color).lineLimit(1)
        Text(setter).font(.system(size: 7, design: .monospaced)).foregroundStyle(.secondary).lineLimit(1)
    }
    .padding(8).background(color.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 8))
}

private func suiteCard(icon: String, title: String, color: Color, desc: String, code: String) -> some View {
    HStack(alignment: .top, spacing: 10) {
        Image(systemName: icon).font(.system(size: 14)).foregroundStyle(color).frame(width: 18)
        VStack(alignment: .leading, spacing: 3) {
            Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(color)
            Text(desc).font(.system(size: 10)).foregroundStyle(.secondary)
            Text(code).font(.system(size: 8, design: .monospaced)).foregroundStyle(color)
                .padding(5).background(color.opacity(0.08)).clipShape(RoundedRectangle(cornerRadius: 5))
        }
    }
    .padding(8).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))
}

private func log(_ text: String, to log: inout [String]) {
    log.insert(text, at: 0)
    if log.count > 5 { log.removeLast() }
}

private func miniLog(_ title: String, entries: [String], color: Color) -> some View {
    VStack(alignment: .leading, spacing: 3) {
        Text(title).font(.system(size: 9, weight: .semibold)).foregroundStyle(color)
        ForEach(entries.prefix(3), id: \.self) { e in
            Text(e).font(.system(size: 8, design: .monospaced)).foregroundStyle(.secondary).lineLimit(1)
        }
        if entries.isEmpty { Text("(none yet)").font(.system(size: 9)).foregroundStyle(Color(.systemGray4)) }
    }
    .frame(maxWidth: .infinity, minHeight: 44, alignment: .topLeading)
    .padding(7).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 7))
}


struct UDFundamentalsExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "UserDefaults — lightweight key-value storage")
            Text("UserDefaults stores small key-value pairs in a property list file. It's backed by an in-memory cache and lazily written to disk. It's suitable for user preferences, app settings, and small state — not for large data or sensitive information.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "Supports: Bool, Int, Double, Float, String, Data, URL, Array, Dictionary, Date. Anything else needs encoding first.", color: .appPurple)
                StepRow(number: 2, text: "UserDefaults.standard — the default store for the app process. Persist immediately when set.", color: .appPurple)
                StepRow(number: 3, text: "UserDefaults(suiteName:) — isolated named store. Required for sharing between app and extensions.", color: .appPurple)
                StepRow(number: 4, text: "removeObject(forKey:) — removes the key. Reading a removed key returns the type's zero value (0, false, \"\").", color: .appPurple)
                StepRow(number: 5, text: "synchronize() — obsolete. UserDefaults automatically syncs to disk. Never call it manually.", color: .appPurple)
                StepRow(number: 6, text: "Thread-safe — reads and writes are safe from any thread, but UI updates from publishers must hop to main.", color: .appPurple)
            }

            CalloutBox(style: .danger, title: "Never store sensitive data in UserDefaults", contentBody: "UserDefaults is stored as a plain-text plist file. It is NOT encrypted and is accessible on jailbroken devices. Store passwords, auth tokens, private keys, and any sensitive user data in the Keychain instead.")

            CodeBlock(code: """
let ud = UserDefaults.standard

// Write
ud.set("Alice", forKey: "username")
ud.set(42,      forKey: "score")
ud.set(true,    forKey: "isPremium")
ud.set(Date(),  forKey: "lastLogin")

// Read (returns type default if key missing)
let name    = ud.string(forKey:  "username")   // String?
let score   = ud.integer(forKey: "score")      // Int (0 if missing)
let premium = ud.bool(forKey:    "isPremium")  // Bool (false if missing)

// Delete
ud.removeObject(forKey: "username")

// Check existence
let exists = ud.object(forKey: "key") != nil  // Any?

// App Group sharing
let shared = UserDefaults(suiteName: "group.com.myapp")
shared?.set(true, forKey: "featureEnabled")
""")
        }
    }
}
