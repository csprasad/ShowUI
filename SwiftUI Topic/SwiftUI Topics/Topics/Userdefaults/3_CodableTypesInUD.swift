//
//
//  3_CodableTypesInUD.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 3: Codable Types in UserDefaults
struct Bookmark: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var title: String
    var url: String
    var isFavourite: Bool = false
}

struct UDCodableVisual: View {
    @State private var selectedDemo = 0
    @State private var bookmarks: [Bookmark] = []
    @State private var newTitle = ""
    @State private var newURL   = "https://"
    @State private var encodeOutput = ""
    @State private var decodeOutput = ""
    @State private var errorMessage = ""

    let demos = ["Encode & store", "Decode & load", "Arrays & nesting"]
    private let udKey = "ud_bookmarks_demo"

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Codable types in UserDefaults", systemImage: "curlybraces.square.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: encodeStoreView
                case 1: decodeLoadView
                default: arraysNestingView
                }
            }
        }
        .onAppear { loadBookmarks() }
    }

    var encodeStoreView: some View {
        VStack(spacing: 8) {
            // Add a bookmark
            VStack(spacing: 6) {
                HStack(spacing: 8) {
                    TextField("Title…", text: $newTitle)
                        .textFieldStyle(.roundedBorder).font(.system(size: 12))
                    TextField("https://…", text: $newURL)
                        .textFieldStyle(.roundedBorder).font(.system(size: 12))
                        .autocorrectionDisabled().textInputAutocapitalization(.never)
                        .keyboardType(.URL)
                }
                Button("+ Add & encode to UserDefaults") {
                    let t = newTitle.trimmingCharacters(in: .whitespaces)
                    guard !t.isEmpty else { return }
                    let bm = Bookmark(title: t, url: newURL)
                    bookmarks.append(bm)
                    saveBookmarks()
                    withAnimation { newTitle = ""; newURL = "https://" }
                }
                .font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                .frame(maxWidth: .infinity).padding(.vertical, 8)
                .background(Color.appPurple).clipShape(RoundedRectangle(cornerRadius: 8))
                .buttonStyle(PressableButtonStyle())
            }

            // Stored items
            if bookmarks.isEmpty {
                Text("No bookmarks yet — add one above").font(.system(size: 11)).foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity).padding(.vertical, 10)
            } else {
                ForEach($bookmarks) { $bm in
                    HStack(spacing: 8) {
                        Image(systemName: "bookmark.fill").foregroundStyle(Color.appPurple).font(.system(size: 12))
                        Text(bm.title).font(.system(size: 12)).lineLimit(1)
                        Spacer()
                        Button { bm.isFavourite.toggle(); saveBookmarks() } label: {
                            Image(systemName: bm.isFavourite ? "heart.fill" : "heart")
                                .foregroundStyle(bm.isFavourite ? Color.animCoral : .secondary)
                        }.buttonStyle(PressableButtonStyle())
                        Button {
                            bookmarks.removeAll { $0.id == bm.id }
                            saveBookmarks()
                        } label: {
                            Image(systemName: "trash").foregroundStyle(Color.animCoral)
                        }.buttonStyle(PressableButtonStyle())
                    }
                    .padding(.horizontal, 10).padding(.vertical, 7)
                    .background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))
                }
            }

            // Encoded preview
            if !encodeOutput.isEmpty {
                Text("Encoded JSON in UserDefaults:")
                    .font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary)
                ScrollView {
                    Text(encodeOutput)
                        .font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .frame(height: 60)
                .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))
            }
        }
        .animation(.spring(response: 0.35), value: bookmarks.count)
    }

    var decodeLoadView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 8) {
                Button("Load from UserDefaults") {
                    loadBookmarks()
                    withAnimation { decodeOutput = "✓ Loaded \(bookmarks.count) bookmarks from key \"\(udKey)\"" }
                }
                .font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                .frame(maxWidth: .infinity).padding(.vertical, 9)
                .background(Color(hex: "#0F766E")).clipShape(RoundedRectangle(cornerRadius: 9))
                .buttonStyle(PressableButtonStyle())

                Button("Corrupt & try load") {
                    UserDefaults.standard.set("this is not JSON!", forKey: udKey)
                    errorMessage = "✗ Decode failed: dataCorrupted — falling back to []"
                    bookmarks = []
                    loadBookmarks()
                }
                .font(.system(size: 12, weight: .semibold)).foregroundStyle(.white)
                .frame(maxWidth: .infinity).padding(.vertical, 9)
                .background(Color.animCoral).clipShape(RoundedRectangle(cornerRadius: 9))
                .buttonStyle(PressableButtonStyle())
            }

            if !decodeOutput.isEmpty {
                Text(decodeOutput).font(.system(size: 11)).foregroundStyle(Color.formGreen)
                    .padding(7).background(Color(hex: "#E1F5EE")).clipShape(RoundedRectangle(cornerRadius: 7))
            }
            if !errorMessage.isEmpty {
                Text(errorMessage).font(.system(size: 11)).foregroundStyle(Color.animCoral)
                    .padding(7).background(Color(hex: "#FCEBEB")).clipShape(RoundedRectangle(cornerRadius: 7))
            }

            codeBlock("""
// Save (encode)
func save<T: Encodable>(_ value: T, key: String) {
    if let data = try? JSONEncoder().encode(value) {
        UserDefaults.standard.set(data, forKey: key)
    }
}

// Load (decode)
func load<T: Decodable>(key: String, as type: T.Type) -> T? {
    guard let data = UserDefaults.standard.data(forKey: key)
    else { return nil }
    return try? JSONDecoder().decode(T.self, from: data)
}

// Usage
save(bookmarks, key: "bookmarks")
let loaded = load(key: "bookmarks", as: [Bookmark].self) ?? []
""")
        }
    }

    var arraysNestingView: some View {
        VStack(spacing: 8) {
            ForEach([
                ("Array<Codable>",    "JSON-encode array → Data → set(data:forKey:)", "[Bookmark] → Data → UD"),
                ("Nested struct",     "Recursive Codable — all nested types must conform", "struct A { var b: B }  // B: Codable"),
                ("Optional fields",   "var x: Int? — encoded as null, decoded as nil",    "nil ↔ null in JSON"),
                ("Default values",    "Use default in init to handle missing fields on decode", "var x = \"\" // survives schema change"),
                ("enum (Codable)",    "Enums with associated values encode as JSON objects", "enum Status { case active(Date) }"),
            ], id: \.0) { type, desc, example in
                HStack(alignment: .top, spacing: 8) {
                    Text(type).font(.system(size: 9, weight: .semibold, design: .monospaced)).foregroundStyle(Color.appPurple).frame(width: 100, alignment: .leading)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(desc).font(.system(size: 10)).foregroundStyle(.secondary)
                        Text(example).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
                    }
                }
                .padding(7).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 7))
            }

            codeBlock("""
// Nested Codable structs
struct UserProfile: Codable {
    var name:        String
    var preferences: Preferences   // Codable nested
    var tags:        [String]      // Array of Codable
    var score:       Int?          // Optional — ok

    struct Preferences: Codable {
        var theme: String  = "system"
        var fontSize: Int  = 16
    }
}

let profile = UserProfile(name: "Alice",
    preferences: .init(), tags: ["swift", "ios"])
if let data = try? JSONEncoder().encode(profile) {
    UserDefaults.standard.set(data, forKey: "profile")
}
""")
        }
    }

    func saveBookmarks() {
        if let data = try? JSONEncoder().encode(bookmarks) {
            UserDefaults.standard.set(data, forKey: udKey)
            if let pretty = try? JSONEncoder().encoded(bookmarks) {
                encodeOutput = String(data: pretty, encoding: .utf8) ?? ""
            } else {
                encodeOutput = String(data: data, encoding: .utf8)?.prefix(200).description ?? ""
            }
        }
        errorMessage = ""
    }

    func loadBookmarks() {
        guard let data = UserDefaults.standard.data(forKey: udKey) else { return }
        if let loaded = try? JSONDecoder().decode([Bookmark].self, from: data) {
            bookmarks = loaded
            errorMessage = ""
        }
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

private extension JSONEncoder {
    func encoded<T: Encodable>(_ value: T) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        return try encoder.encode(value)
    }
}

struct UDCodableExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Codable types in UserDefaults")
            Text("UserDefaults natively supports only primitive types. For custom structs and classes, encode to Data with JSONEncoder first, then store the Data. On retrieval, decode with JSONDecoder. This pattern works for any Codable type.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "struct MyType: Codable { } — conformance is usually automatic if all properties are Codable.", color: .appPurple)
                StepRow(number: 2, text: "JSONEncoder().encode(value) → Data → UserDefaults.set(data, forKey:)", color: .appPurple)
                StepRow(number: 3, text: "UserDefaults.data(forKey:) → Data → JSONDecoder().decode(T.self, from: data)", color: .appPurple)
                StepRow(number: 4, text: "Always provide default values in struct init — protects against schema changes on app updates.", color: .appPurple)
                StepRow(number: 5, text: "try? — safe decode. Returns nil on failure. Log the error in production; don't crash.", color: .appPurple)
            }

            CalloutBox(style: .warning, title: "Add default values for schema stability", contentBody: "When you add a new property to a Codable struct stored in UserDefaults, existing users' saved data won't have that key. Always provide a default value (var newProp: String = \"\") so the decoder doesn't fail on the missing key during the first launch after an update.")

            CodeBlock(code: """
struct Settings: Codable {
    var theme:     String = "system"   // defaults protect old data
    var fontSize:  Int    = 16
    var showBadge: Bool   = true
}

// Generic helpers — reuse everywhere
extension UserDefaults {
    func setCodable<T: Encodable>(_ value: T, forKey key: String) {
        if let data = try? JSONEncoder().encode(value) {
            set(data, forKey: key)
        }
    }

    func codable<T: Decodable>(forKey key: String, as type: T.Type) -> T? {
        guard let data = self.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }
}

// Usage
UserDefaults.standard.setCodable(settings, forKey: "settings")
let loaded = UserDefaults.standard.codable(
    forKey: "settings", as: Settings.self
) ?? Settings()
""")
        }
    }
}
