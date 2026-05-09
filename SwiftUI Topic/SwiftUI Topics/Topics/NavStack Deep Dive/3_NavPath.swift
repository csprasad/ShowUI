import SwiftUI

// MARK: - LESSON 3: NavigationPath

struct NavDeepPathVisual: View {
    @State private var path = NavigationPath()
    @State private var selectedDemo = 0
    let demos = ["Push / pop path", "Deep link sim", "Path inspector"]
    let items = NavDemoItem.samples

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("NavigationPath", systemImage: "point.3.connected.trianglepath.dotted")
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
                    // Live push/pop via path
                    VStack(spacing: 8) {
                        // Path visualiser
                        pathVisualiser

                        // Control buttons
                        HStack(spacing: 6) {
                            ForEach(items.prefix(3)) { item in
                                Button("→ \(item.title.prefix(4))") {
                                    withAnimation { path.append(item) }
                                }
                                .font(.system(size: 11, weight: .semibold)).foregroundStyle(.white)
                                .padding(.horizontal, 10).padding(.vertical, 7)
                                .background(item.color).clipShape(RoundedRectangle(cornerRadius: 8))
                                .buttonStyle(PressableButtonStyle())
                            }
                        }

                        HStack(spacing: 6) {
                            Button("Pop 1") {
                                withAnimation { if !path.isEmpty { path.removeLast() } }
                            }
                            .disabled(path.isEmpty)
                            .font(.system(size: 11, weight: .semibold)).foregroundStyle(Color.appBlue)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(Color.appBlueLight).clipShape(RoundedRectangle(cornerRadius: 8))
                            .buttonStyle(PressableButtonStyle())

                            Button("Root") {
                                withAnimation { path.removeLast(path.count) }
                            }
                            .disabled(path.isEmpty)
                            .font(.system(size: 11, weight: .semibold)).foregroundStyle(.white)
                            .padding(.horizontal, 12).padding(.vertical, 7)
                            .background(path.isEmpty ? Color(.systemGray4) : Color.animCoral)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .buttonStyle(PressableButtonStyle())
                        }

                        NavigationStack(path: $path) {
                            List(items) { item in
                                Button {
                                    withAnimation { path.append(item) }
                                } label: {
                                    HStack(spacing: 10) {
                                        Image(systemName: item.icon).foregroundStyle(item.color).frame(width: 20)
                                        Text(item.title).font(.system(size: 13))
                                    }
                                }
                                .buttonStyle(PressableButtonStyle())
                            }
                            .navigationTitle("Topics")
                            .navigationBarTitleDisplayMode(.inline)
                            .navigationDestination(for: NavDemoItem.self) { item in
                                NavMockScreen(title: item.title, subtitle: item.subtitle, color: item.color, depth: path.count)
                                    .navigationTitle(item.title)
                                    .navigationBarTitleDisplayMode(.inline)
                            }
                        }
                        .frame(height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 12))
                        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color(.systemFill), lineWidth: 0.5))
                    }

                case 1:
                    // Deep link simulation
                    VStack(spacing: 10) {
                        Text("Simulate opening a deep link URL").font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)

                        let deepLinks: [(label: String, items: [NavDemoItem])] = [
                            ("Open Swift", [items[0]]),
                            ("Swift → SwiftUI", [items[0], items[1]]),
                            ("Swift → Combine → CoreData", [items[0], items[2], items[3]]),
                        ]

                        ForEach(deepLinks, id: \.label) { link in
                            Button {
                                withAnimation(.spring(response: 0.4)) {
                                    path = NavigationPath()
                                    for item in link.items { path.append(item) }
                                }
                            } label: {
                                HStack(spacing: 8) {
                                    Image(systemName: "link.badge.plus").font(.system(size: 14)).foregroundStyle(Color.appBlue)
                                    Text(link.label).font(.system(size: 13, weight: .medium))
                                    Spacer()
                                    Text("\(link.items.count) levels")
                                        .font(.system(size: 10)).foregroundStyle(.secondary)
                                    Image(systemName: "chevron.right").font(.system(size: 11)).foregroundStyle(.secondary)
                                }
                                .padding(.horizontal, 12).padding(.vertical, 10)
                                .background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 10))
                            }
                            .buttonStyle(PressableButtonStyle())
                        }

                        pathVisualiser
                    }

                default:
                    // Path API inspector
                    VStack(spacing: 8) {
                        let apis: [(String, String, Color)] = [
                            ("path.append(value)", "Push any Hashable value", .appBlue),
                            ("path.removeLast()", "Pop top item", .appBlue),
                            ("path.removeLast(n)", "Pop n items", .appBlue),
                            ("path.removeLast(path.count)", "Pop to root", .animCoral),
                            ("path.count", "Current depth", .appForestGreen),
                            ("path.isEmpty", "At root?", .appForestGreen),
                            ("NavigationPath()", "Create empty path", .appBlue),
                            ("NavigationPath(codable)", "Restore from JSON", .appIndigo),
                        ]
                        ForEach(apis, id: \.0) { api, desc, color in
                            HStack(spacing: 8) {
                                Text(api).font(.system(size: 9, design: .monospaced)).foregroundStyle(color)
                                    .padding(.horizontal, 6).padding(.vertical, 3)
                                    .background(color.opacity(0.1)).clipShape(RoundedRectangle(cornerRadius: 4))
                                Text(desc).font(.system(size: 10)).foregroundStyle(.secondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    }
                }
            }
        }
    }

    var pathVisualiser: some View {
        HStack(spacing: 4) {
            Text("Path:")
                .font(.system(size: 10, weight: .semibold)).foregroundStyle(.secondary)
            if path.isEmpty {
                Text("[ root ]")
                    .font(.system(size: 10, design: .monospaced)).foregroundStyle(.secondary)
            } else {
                Text("depth \(path.count)")
                    .font(.system(size: 10, design: .monospaced)).foregroundStyle(Color.appBlue)
            }
            Spacer()
        }
        .padding(8).background(Color.appBlueLight).clipShape(RoundedRectangle(cornerRadius: 8))
        .animation(.spring(response: 0.3), value: path.count)
    }
}

struct NavDeepPathExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "NavigationPath — programmatic navigation")
            Text("NavigationPath is a type-erased stack of Hashable values. Binding it to NavigationStack gives full programmatic control: push values, pop to root, deep link from a URL, and even serialize/restore the path across app launches.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "@State var path = NavigationPath() — declare at the view that owns navigation.", color: .appBlue)
                StepRow(number: 2, text: "NavigationStack(path: $path) { } — bind path to the stack.", color: .appBlue)
                StepRow(number: 3, text: "path.append(value) — push any Hashable value. Stack shows the matching destination.", color: .appBlue)
                StepRow(number: 4, text: "path.removeLast(path.count) — pop back to root. path.removeLast() — pop one.", color: .appBlue)
                StepRow(number: 5, text: "NavigationPath is Codable — encode to JSON for deep link restoration and state saving.", color: .appBlue)
            }

            CalloutBox(style: .success, title: "Deep links via path manipulation", contentBody: "When an app receives a deep link URL, decode it into a sequence of route values and set path to that sequence. NavigationStack immediately shows the correct destination without animating through intermediate screens.")

            CodeBlock(code: """
@State private var path = NavigationPath()

NavigationStack(path: $path) {
    RootView()
        .navigationDestination(for: Item.self) { item in
            ItemDetail(item: item)
        }
}

// Push — navigate programmatically
path.append(selectedItem)

// Pop one level
path.removeLast()

// Pop to root
path.removeLast(path.count)

// Deep link — set multiple levels at once
.onOpenURL { url in
    let route = parseURL(url)    // decode URL to values
    path = NavigationPath(route) // set all at once
}

// Serialize for state restoration
let data = try? JSONEncoder().encode(path.codable)
UserDefaults.standard.set(data, forKey: "navPath")
""")
        }
    }
}
