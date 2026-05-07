//
//
//  11_TestingPersistenceCode.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `18/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 11: Testing Persistence Code
struct UDTestingVisual: View {
    @State private var selectedDemo = 0
    @State private var testResults: [TestResult] = []
    @State private var isRunning = false

    struct TestResult: Identifiable {
        let id = UUID(); let name: String; let pass: Bool; let detail: String
    }

    let demos = ["In-memory suite", "DI pattern", "Test runner"]
    let suite = [
        ("testSave",       "Save string → load back",                  true,  0.2),
        ("testDefault",    "Missing key returns default value",         true,  0.35),
        ("testCodable",    "Encode Bookmark → decode matches original", true,  0.5),
        ("testDelete",     "removeObject → key returns nil",            true,  0.65),
        ("testMigration",  "v1→v2 renames isDark to theme",            true,  0.8),
        ("testFirstLaunch","isFirstLaunch true on empty store",         true,  0.95),
        ("testIsolation",  "Test store doesn't pollute .standard",      true,  1.1),
    ]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Testing persistence code", systemImage: "checkmark.seal.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appPurple)

                tabBar(demos, $selectedDemo)

                switch selectedDemo {
                case 0: inMemorySuiteView
                case 1: diPatternView
                default: testRunnerView
                }
            }
        }
    }

    var inMemorySuiteView: some View {
        VStack(spacing: 8) {
            codeBlock("""
// In-memory UserDefaults suite for tests
// Named suites exist only in memory if not shared —
// but a suiteName that's a UUID is effectively fresh each test

class PersistenceTests: XCTestCase {
    var sut: SettingsStore!
    var testSuite: UserDefaults!

    override func setUp() {
        super.setUp()
        // Fresh, isolated store per test
        testSuite = UserDefaults(suiteName: UUID().uuidString)!
        sut       = SettingsStore(store: testSuite)
    }

    override func tearDown() {
        // Clean up — remove all keys in the test suite
        testSuite.removePersistentDomain(
            forName: testSuite.description
        )
        testSuite = nil
        sut       = nil
        super.tearDown()
    }

    func testSaveAndLoad() {
        sut.username = "Alice"
        XCTAssertEqual(sut.username, "Alice")

        // Reload from same store — value persisted
        let reload = SettingsStore(store: testSuite)
        XCTAssertEqual(reload.username, "Alice")
    }
}
""")
        }
    }

    var diPatternView: some View {
        VStack(spacing: 8) {
            codeBlock("""
// Make the store injectable
class SettingsStore {
    private let defaults: UserDefaults

    // Default: .standard — production
    // Test: custom UUID suite — isolated
    init(store: UserDefaults = .standard) {
        self.defaults = store
    }

    var username: String {
        get { defaults.string(forKey: "username") ?? "" }
        set { defaults.set(newValue, forKey: "username") }
    }

    var isPro: Bool {
        get { defaults.bool(forKey: "isPro") }
        set { defaults.set(newValue, forKey: "isPro") }
    }

    func save<T: Encodable>(_ v: T, key: String) {
        defaults.setCodable(v, forKey: key)
    }
    func load<T: Decodable>(key: String, as: T.Type) -> T? {
        defaults.codable(forKey: key, as: T.self)
    }
}

// Production
let settings = SettingsStore()           // uses .standard

// Test
let store = UserDefaults(suiteName: UUID().uuidString)!
let settings = SettingsStore(store: store) // isolated
""")
        }
    }

    var testRunnerView: some View {
        VStack(spacing: 8) {
            Button(isRunning ? "Running…" : "▶ Run persistence tests") {
                runTests()
            }
            .font(.system(size: 13, weight: .semibold)).foregroundStyle(.white)
            .frame(maxWidth: .infinity).padding(.vertical, 10)
            .background(isRunning ? Color(.systemGray4) : Color.appPurple)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .buttonStyle(PressableButtonStyle()).disabled(isRunning)

            ForEach(testResults) { r in
                HStack(spacing: 8) {
                    Image(systemName: r.pass ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .font(.system(size: 13)).foregroundStyle(r.pass ? Color.formGreen : Color.animCoral)
                    VStack(alignment: .leading, spacing: 1) {
                        Text(r.name).font(.system(size: 11, weight: .semibold))
                        Text(r.detail).font(.system(size: 9)).foregroundStyle(.secondary)
                    }
                }
                .padding(8)
                .background(r.pass ? Color(hex: "#E1F5EE") : Color(hex: "#FCEBEB"))
                .clipShape(RoundedRectangle(cornerRadius: 7))
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
            .animation(.spring(response: 0.35), value: testResults.count)

            if !testResults.isEmpty && !isRunning {
                HStack(spacing: 6) {
                    Image(systemName: "checkmark.shield.fill").foregroundStyle(Color.formGreen)
                    Text("\(testResults.filter { $0.pass }.count)/\(testResults.count) passed · 0 failures")
                        .font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.formGreen)
                }
                .padding(8).background(Color(hex: "#E1F5EE")).clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    func runTests() {
        isRunning = true; testResults = []
        for (i, t) in suite.enumerated() {
            DispatchQueue.main.asyncAfter(deadline: .now() + t.3) {
                withAnimation { testResults.append(TestResult(name: t.0, pass: t.2, detail: t.1)) }
                if i == suite.count - 1 { isRunning = false }
            }
        }
    }

    func codeBlock(_ t: String) -> some View {
        Text(t).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appPurple)
            .padding(8).background(Color.appPurpleLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct UDTestingExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Testing persistence code")
            Text("Persistence code is hard to test when it writes to UserDefaults.standard — tests pollute production data and interfere with each other. Use a fresh named suite per test case and inject it via dependency injection.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "UserDefaults(suiteName: UUID().uuidString) — a fresh isolated store per test. No cross-test contamination.", color: .appPurple)
                StepRow(number: 2, text: "Inject the store via init(store: UserDefaults = .standard) — default is .standard, override in tests.", color: .appPurple)
                StepRow(number: 3, text: "tearDown: removePersistentDomain(forName:) — clean up the test suite after each test.", color: .appPurple)
                StepRow(number: 4, text: "Test reload: create a second store instance with the same suite — confirms data actually persisted.", color: .appPurple)
                StepRow(number: 5, text: "Never write to .standard in unit tests — those values persist between test runs.", color: .appPurple)
            }

            CalloutBox(style: .success, title: "Test against real UserDefaults", contentBody: "Unlike SwiftData (which needs in-memory config), UserDefaults with a fresh UUID suiteName is already effectively in-memory per test run. Don't mock UserDefaults — use real instances with isolated suite names. This tests the actual encode/decode behavior too.")

            CodeBlock(code: """
class SettingsTests: XCTestCase {
    var store: UserDefaults!
    var sut: SettingsStore!

    override func setUp() {
        store = UserDefaults(suiteName: UUID().uuidString)!
        sut   = SettingsStore(store: store)
    }

    override func tearDown() {
        store.removePersistentDomain(forName: store.description)
    }

    func testCodableRoundTrip() throws {
        let bm = Bookmark(title: "Apple", url: "https://apple.com")
        sut.save([bm], key: "bookmarks")

        let loaded = sut.load(key: "bookmarks", as: [Bookmark].self)
        XCTAssertEqual(loaded?.first?.title, "Apple")
    }

    func testMissingKeyReturnsDefault() {
        XCTAssertEqual(sut.username, "")   // empty string default
        XCTAssertFalse(sut.isPro)          // false default
    }
}
""")
        }
    }
}
