import SwiftUI

// MARK: - LESSON 7: Deep Links & State Restore
struct NavDeepLinkVisual: View {
    @State private var path        = NavigationPath()
    @State private var lastURL     = "None"
    @State private var selectedDemo = 0
    let demos = ["URL routing", "Codable path", "onOpenURL"]
    let items = NavDemoItem.samples

    // Simulated URL patterns
    struct DeepLinkRoute {
        let label: String
        let url: String
        let items: [NavDemoItem]
    }

    var deepLinks: [DeepLinkRoute] {[
        DeepLinkRoute(label: "Home", url: "myapp://home", items: []),
        DeepLinkRoute(label: "Swift topic", url: "myapp://topic/swift", items: [items[0]]),
        DeepLinkRoute(label: "SwiftUI detail", url: "myapp://topic/swiftui", items: [items[0], items[1]]),
        DeepLinkRoute(label: "Deep: 3 levels", url: "myapp://topic/combine", items: [items[0], items[1], items[2]]),
    ]}

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Deep links & state restore", systemImage: "link.badge.plus")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appBlue)

                HStack(spacing: 8) {
                    ForEach(demos.indices, id: \.self) { i in
                        Button {
                            withAnimation(.spring(response: 0.3)) { selectedDemo = i; path = NavigationPath() }
                        } label: {
                            Text(demos[i])
                                .font(.system(size: 11, weight: selectedDemo == i ? .semibold : .regular))
                                .foregroundStyle(selectedDemo == i ? Color.appBlue : .secondary)
                                .frame(maxWidth: .infinity).padding(.vertical, 7)
                                .background(selectedDemo == i ? Color.appBlueLight : Color(.systemFill))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }

                switch selectedDemo {
                case 0:
                    // URL route simulation
                    VStack(spacing: 10) {
                        Text("Tap a URL to simulate deep link navigation")
                            .font(.system(size: 11)).foregroundStyle(.secondary)

                        ForEach(deepLinks, id: \.url) { route in
                            Button {
                                withAnimation(.spring(response: 0.4)) {
                                    path = NavigationPath()
                                    for item in route.items { path.append(item) }
                                    lastURL = route.url
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "link").font(.system(size: 12)).foregroundStyle(Color.appBlue)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(route.label).font(.system(size: 12, weight: .semibold))
                                        Text(route.url).font(.system(size: 10, design: .monospaced)).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("depth \(route.items.count)").font(.system(size: 10)).foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 10).padding(.vertical, 8)
                                .background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .buttonStyle(PressableButtonStyle())
                        }

                        HStack(spacing: 8) {
                            Image(systemName: "arrow.right.circle.fill").font(.system(size: 12)).foregroundStyle(Color.appBlue)
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Active URL: \(lastURL)").font(.system(size: 10, design: .monospaced))
                                Text("Depth: \(path.count)").font(.system(size: 10)).foregroundStyle(.secondary)
                            }
                        }
                        .padding(8).background(Color.appBlueLight).clipShape(RoundedRectangle(cornerRadius: 8))
                        .animation(.spring(response: 0.3), value: path.count)
                    }

                case 1:
                    // Codable path
                    VStack(spacing: 10) {
                        Text("NavigationPath is Codable — serialize to JSON for state restoration").font(.system(size: 11)).foregroundStyle(.secondary)

                        codeBlock("""
// Save path to UserDefaults
func savePath(_ path: NavigationPath) {
    if let repr = path.codable,
       let data = try? JSONEncoder().encode(repr) {
        UserDefaults.standard.set(data, forKey: "navPath")
    }
}

// Restore path on launch
func loadPath() -> NavigationPath {
    guard
        let data = UserDefaults.standard.data(forKey: "navPath"),
        let repr = try? JSONDecoder().decode(
            NavigationPath.CodableRepresentation.self,
            from: data
        )
    else { return NavigationPath() }
    return NavigationPath(repr)
}
""")

                        HStack(spacing: 6) {
                            Image(systemName: "info.circle.fill").font(.system(size: 12)).foregroundStyle(Color.appBlue)
                            Text("All types in the path must be Codable for path.codable to return non-nil.")
                                .font(.system(size: 11)).foregroundStyle(.secondary)
                        }
                        .padding(8).background(Color.appBlueLight).clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                default:
                    // onOpenURL pattern
                    VStack(spacing: 10) {
                        Text("Handle URLs in the app with .onOpenURL").font(.system(size: 11)).foregroundStyle(.secondary)

                        codeBlock("""
// Register URL scheme in Info.plist
// CFBundleURLSchemes: ["myapp"]

NavigationStack(path: $path) {
    RootView()
        .navigationDestination(for: Item.self) { item in
            ItemDetail(item: item)
        }
}
.onOpenURL { url in
    // myapp://item/42 → push item 42
    guard url.scheme == "myapp" else { return }
    let components = url.pathComponents

    if components.contains("item"),
       let idStr = components.last,
       let item = items.first(where: { \"\\($0.id)\" == idStr }) {
        path.removeLast(path.count)   // go to root first
        path.append(item)              // then push
    }
}
""")
                    }
                }
            }
        }
    }

    func codeBlock(_ text: String) -> some View {
        Text(text).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appBlue)
            .padding(10).background(Color.appBlueLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct NavDeepLinkExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Deep links and state restoration")
            Text(".onOpenURL receives external URLs when your app is opened from a link. Parse the URL into route values, then manipulate the NavigationPath to navigate directly to the destination — even multiple levels deep, instantly.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "Register URL scheme in Info.plist — CFBundleURLSchemes: [\"myapp\"]", color: .appBlue)
                StepRow(number: 2, text: ".onOpenURL { url in } — fires when the app opens from a URL.", color: .appBlue)
                StepRow(number: 3, text: "Parse URL → route values → set path. path.removeLast(path.count) first, then append.", color: .appBlue)
                StepRow(number: 4, text: "path.codable — serialize to JSON. Restore with NavigationPath(codable:).", color: .appBlue)
                StepRow(number: 5, text: "Scene phase .background → save path. .active → restore path for state restoration.", color: .appBlue)
            }

            CalloutBox(style: .info, title: "Universal links vs custom schemes", contentBody: "Custom URL schemes (myapp://) are simple but any app can intercept them. Universal links (https://yoursite.com/item/42) are tied to your domain via Apple App Site Association and are more secure. For production apps, prefer universal links.")

            CodeBlock(code: """
// State restoration pattern
@Environment(\\.scenePhase) var scenePhase
@State private var path = loadSavedPath()

NavigationStack(path: $path) { content }
.onChange(of: scenePhase) { _, phase in
    switch phase {
    case .background:
        savePath(path)      // save before backgrounding
    case .active:
        path = loadPath()   // restore on activation
    default: break
    }
}

// Deep link
.onOpenURL { url in
    let route = Router.parse(url)
    withAnimation {
        path = NavigationPath()
        route.forEach { path.append($0) }
    }
}
""")
        }
    }
}
