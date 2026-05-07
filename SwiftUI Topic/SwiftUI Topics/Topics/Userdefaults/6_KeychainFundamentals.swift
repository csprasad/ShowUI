//
//
//  6_KeychainFundamentals.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 6: Keychain Fundamentals
// Simple Keychain helper for the demo
enum KeychainHelper {
    static func save(_ value: String, service: String, account: String) -> Bool {
        let data = value.data(using: .utf8)!
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
            kSecValueData:   data,
        ]
        SecItemDelete(query as CFDictionary)
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    static func load(service: String, account: String) -> String? {
        let query: [CFString: Any] = [
            kSecClass:            kSecClassGenericPassword,
            kSecAttrService:      service,
            kSecAttrAccount:      account,
            kSecReturnData:       kCFBooleanTrue!,
            kSecMatchLimit:       kSecMatchLimitOne,
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let str  = String(data: data, encoding: .utf8)
        else { return nil }
        return str
    }

    static func delete(service: String, account: String) -> Bool {
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account,
        ]
        return SecItemDelete(query as CFDictionary) == errSecSuccess
    }
}

struct UDKeychainVisual: View {
    @State private var selectedDemo = 0
    @State private var tokenInput   = ""
    @State private var savedToken   = ""
    @State private var keychainLog: [String] = []
    @State private var isTokenVisible = false

    let demos = ["Save & load", "Attributes", "Error codes"]
    let service = "com.showui.demo"
    let account = "authToken"

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Keychain fundamentals", systemImage: "lock.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: saveLoadView
                case 1: attributesView
                default: errorCodesView
                }
            }
        }
        .onAppear {
            if let t = KeychainHelper.load(service: service, account: account) {
                savedToken = t
            }
        }
    }

    var saveLoadView: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "lock.shield.fill").foregroundStyle(Color.appPurple).font(.system(size: 12))
                Text("Keychain is encrypted, sandboxed, and survives app reinstall")
                    .font(.system(size: 11)).foregroundStyle(.secondary)
            }
            .padding(7).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 7))

            HStack(spacing: 8) {
                if isTokenVisible {
                    TextField("Token value…", text: $tokenInput)
                        .textFieldStyle(.roundedBorder).font(.system(size: 12))
                        .autocorrectionDisabled().textInputAutocapitalization(.never)
                } else {
                    SecureField("Token value…", text: $tokenInput)
                        .textFieldStyle(.roundedBorder).font(.system(size: 12))
                }
                Button { isTokenVisible.toggle() } label: {
                    Image(systemName: isTokenVisible ? "eye.slash" : "eye")
                        .foregroundStyle(.secondary)
                }.buttonStyle(PressableButtonStyle())
            }

            HStack(spacing: 8) {
                Button("Save to Keychain") {
                    let v = tokenInput.trimmingCharacters(in: .whitespaces)
                    guard !v.isEmpty else { return }
                    let ok = KeychainHelper.save(v, service: service, account: account)
                    withAnimation {
                        savedToken = v; tokenInput = ""
                        keychainLog.insert(ok ? "✓ SecItemAdd succeeded" : "✗ SecItemAdd failed", at: 0)
                    }
                }.udButton(.appPurple)

                Button("Load") {
                    if let t = KeychainHelper.load(service: service, account: account) {
                        withAnimation { savedToken = t; keychainLog.insert("✓ Loaded: \"\(t.prefix(12))…\"", at: 0) }
                    } else {
                        withAnimation { keychainLog.insert("✗ Not found (errSecItemNotFound)", at: 0) }
                    }
                }.udButton(Color(hex: "#0F766E"))

                Button("Delete") {
                    let ok = KeychainHelper.delete(service: service, account: account)
                    withAnimation { savedToken = ""; keychainLog.insert(ok ? "✓ Deleted" : "✗ Not found", at: 0) }
                }.udButton(.animCoral)
            }

            if !savedToken.isEmpty {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.shield.fill").foregroundStyle(Color.formGreen)
                    Text("Stored: \(String(savedToken.prefix(16)))\(savedToken.count > 16 ? "…" : "")")
                        .font(.system(size: 11, design: .monospaced)).foregroundStyle(.secondary)
                }
                .padding(7).background(Color(hex: "#E1F5EE")).clipShape(RoundedRectangle(cornerRadius: 7))
            }

            VStack(alignment: .leading, spacing: 3) {
                ForEach(keychainLog.prefix(4), id: \.self) { e in
                    Text(e).font(.system(size: 10, design: .monospaced)).foregroundStyle(.secondary)
                }
                if keychainLog.isEmpty { Text("(no operations yet)").font(.system(size: 10)).foregroundStyle(Color(.systemGray4)) }
            }
            .frame(maxWidth: .infinity, minHeight: 40, alignment: .topLeading)
            .padding(8).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    var attributesView: some View {
        VStack(spacing: 8) {
            Text("Key Keychain query attributes").font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appPurple)
            ForEach([
                ("kSecClass",             "kSecClassGenericPassword / kSecClassInternetPassword",         "Item type"),
                ("kSecAttrService",       "Your bundle ID or service name string",                        "Groups related items"),
                ("kSecAttrAccount",       "Username, userId, or logical name",                            "Identifies the item"),
                ("kSecValueData",         "Data (from string.data(using: .utf8))",                        "The secret payload"),
                ("kSecAttrAccessible",    "kSecAttrAccessibleAfterFirstUnlock (best for background)",     "When it can be read"),
                ("kSecReturnData",        "kCFBooleanTrue — include data in query result",                "Read-back flag"),
                ("kSecMatchLimit",        "kSecMatchLimitOne vs kSecMatchLimitAll",                       "One or many results"),
            ], id: \.0) { attr, value, desc in
                HStack(alignment: .top, spacing: 6) {
                    Text(attr).font(.system(size: 7, weight: .semibold, design: .monospaced)).foregroundStyle(Color.appPurple).frame(width: 100, alignment: .leading)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(value).font(.system(size: 7, design: .monospaced)).foregroundStyle(.secondary)
                        Text(desc).font(.system(size: 9)).foregroundStyle(.secondary)
                    }
                }
                .padding(6).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 6))
            }
        }
    }

    var errorCodesView: some View {
        VStack(spacing: 8) {
            ForEach([
                ("errSecSuccess",         "0",      "Operation succeeded",                              Color.formGreen),
                ("errSecItemNotFound",    "-25300", "No item matches the query",                        Color.animAmber),
                ("errSecDuplicateItem",   "-25299", "An item already exists — delete before adding",    Color.animCoral),
                ("errSecAuthFailed",      "-25293", "Authentication failed (biometric cancelled)",      Color.animCoral),
                ("errSecInteractionNotAllowed", "-25308", "Device is locked — use kSecAttrAccessibleAfterFirstUnlock", Color.animAmber),
            ], id: \.0) { name, code, desc, color in
                HStack(alignment: .top, spacing: 8) {
                    Text(code).font(.system(size: 9, design: .monospaced)).foregroundStyle(color).frame(width: 48)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(name).font(.system(size: 9, weight: .semibold, design: .monospaced)).foregroundStyle(color)
                        Text(desc).font(.system(size: 10)).foregroundStyle(.secondary)
                    }
                }
                .padding(7).background(color.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 7))
            }

            codeBlock("""
// Handle errSecDuplicateItem:
// Delete first, then add
SecItemDelete(query as CFDictionary)
let status = SecItemAdd(addQuery as CFDictionary, nil)

// Update existing item (better for rotation):
let updateQuery: [CFString: Any] = [
    kSecClass: kSecClassGenericPassword,
    kSecAttrService: service, kSecAttrAccount: account
]
let attrs: [CFString: Any] = [kSecValueData: newData]
SecItemUpdate(updateQuery as CFDictionary, attrs as CFDictionary)
""")
        }
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDKeychainExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Keychain — secure encrypted storage")
            Text("The Keychain stores sensitive data — passwords, tokens, keys — encrypted at rest and protected by the device passcode and Secure Enclave. It persists across app reinstalls and is sandboxed per app (or shared via Keychain Access Groups).")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "SecItemAdd — write. SecItemCopyMatching — read. SecItemUpdate — modify. SecItemDelete — remove.", color: .appPurple)
                StepRow(number: 2, text: "Query dictionary: kSecClass + kSecAttrService + kSecAttrAccount identifies an item uniquely.", color: .appPurple)
                StepRow(number: 3, text: "kSecAttrAccessible — controls when the item is readable. Use .afterFirstUnlock for background tasks.", color: .appPurple)
                StepRow(number: 4, text: "errSecDuplicateItem — delete before add, or use SecItemUpdate to replace an existing value.", color: .appPurple)
                StepRow(number: 5, text: "Keychain Access Groups — share items between app, extensions, and other apps from the same team.", color: .appPurple)
                StepRow(number: 6, text: "Never store in UserDefaults: API tokens, session cookies, passwords, biometric data, private keys.", color: .appPurple)
            }

            CalloutBox(style: .success, title: "Keychain survives reinstall", contentBody: "Unlike UserDefaults and file system data which are deleted on reinstall, Keychain items persist. This means tokens from a previous install can be found on first launch after reinstall. Always check for existing items on fresh install and clean up if needed.")

            CodeBlock(code: """
// Simple Keychain wrapper
struct KeychainStore {
    static func save(_ value: String, for key: String) {
        let data  = Data(value.utf8)
        let query: [CFString: Any] = [
            kSecClass:            kSecClassGenericPassword,
            kSecAttrService:      Bundle.main.bundleIdentifier ?? "app",
            kSecAttrAccount:      key,
            kSecAttrAccessible:   kSecAttrAccessibleAfterFirstUnlock,
            kSecValueData:        data,
        ]
        SecItemDelete(query as CFDictionary)  // remove existing
        SecItemAdd(query as CFDictionary, nil)
    }

    static func load(for key: String) -> String? {
        let query: [CFString: Any] = [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrService: Bundle.main.bundleIdentifier ?? "app",
            kSecAttrAccount: key,
            kSecReturnData:  true,
            kSecMatchLimit:  kSecMatchLimitOne,
        ]
        var item: AnyObject?
        guard SecItemCopyMatching(query as CFDictionary, &item) == errSecSuccess,
              let data = item as? Data
        else { return nil }
        return String(data: data, encoding: .utf8)
    }
}
""")
        }
    }
}

extension View {
    func udButton(_ color: Color) -> some View {
        self.font(.system(size: 11, weight: .semibold)).foregroundStyle(.white)
            .padding(.horizontal, 10).padding(.vertical, 6)
            .background(color).clipShape(RoundedRectangle(cornerRadius: 7))
            .buttonStyle(PressableButtonStyle())
    }
}

