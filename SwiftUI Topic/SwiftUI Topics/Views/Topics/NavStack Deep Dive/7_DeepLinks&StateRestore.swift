//
//
//  7_DeepLinks&StateRestore.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `16/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 7: Deep Links & State Restore

struct NavDeepLinkVisual: View {
    @State private var selectedStep = 0
    let steps = ["URL Routing", "State Restore", "onOpenURL"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Deep links & state restore", systemImage: "link.badge.plus")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.navBlue)

                // Tab Picker matching your established production style
                HStack(spacing: 8) {
                    ForEach(steps.indices, id: \.self) { i in
                        Button {
                            withAnimation(.spring(response: 0.35)) { selectedStep = i }
                        } label: {
                            Text(steps[i])
                                .font(.system(size: 11, weight: selectedStep == i ? .semibold : .regular))
                                .foregroundStyle(selectedStep == i ? Color.navBlue : .secondary)
                                .frame(maxWidth: .infinity).padding(.vertical, 7)
                                .background(selectedStep == i ? Color.navBlueLight : Color(.systemFill))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                        .buttonStyle(PressableButtonStyle())
                    }
                }

                // Interactive Diagram Area
                ZStack {
                    Color(.secondarySystemBackground)
                    deepLinkDiagram.padding(12)
                }
                .frame(maxWidth: .infinity).frame(height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .animation(.spring(response: 0.4), value: selectedStep)

                // Descriptions mapping to NavDeepLinkExplanation steps
                let descs = [
                    "Step 2 & 3: Parse the incoming URL to create a set of Hashable values. Update the path to navigate instantly.",
                    "Step 4 & 5: NavigationPath.CodableRepresentation allows you to save and restore the stack across sessions.",
                    "Step 1: Register your custom scheme in Info.plist to allow the system to route external links to your app."
                ]
                
                Text(descs[selectedStep])
                    .font(.system(size: 12)).foregroundStyle(.secondary).lineSpacing(2)
            }
        }
    }

    @ViewBuilder
    private var deepLinkDiagram: some View {
        switch selectedStep {
        case 0: // URL Routing
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "link").foregroundStyle(.secondary)
                    Text("myapp://topic/swiftui").font(.system(size: 9, design: .monospaced))
                }
                .padding(6).background(Color.white).cornerRadius(6)
                
                Image(systemName: "arrow.down").font(.system(size: 10)).foregroundStyle(.tertiary)
                
                HStack(spacing: 12) {
                    navCodeChip("path = NavPath([item])", color: .navBlue)
                    NavScreenMock(title: "SwiftUI", color: .navBlue, isTop: true, hasBackButton: true)
                }
            }

        case 1: // State Restore
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    navCodeChip("path.codable", color: .ndBlue)
                    navCodeChip("JSONEncoder().encode", color: .ndBlue)
                }
                Image(systemName: "arrow.right.to.line.compact").font(.system(size: 14)).foregroundStyle(.secondary)
                VStack(spacing: 4) {
                    Image(systemName: "internaldrive").font(.title3).foregroundStyle(.secondary)
                    Text("UserDefaults").font(.system(size: 8, weight: .bold)).foregroundStyle(.secondary)
                }
            }

        default: // onOpenURL
            HStack(spacing: 15) {
                VStack(alignment: .leading, spacing: 6) {
                    navCodeChip(".onOpenURL { url in }", color: .ndBlue)
                    Text("Router.parse(url)").font(.system(size: 8, design: .monospaced)).foregroundStyle(.secondary)
                }
                Image(systemName: "arrow.right").font(.system(size: 12)).foregroundStyle(.tertiary)
                VStack(spacing: 4) {
                    NavScreenMock(title: "Deep Linked", color: .navBlue, isTop: true, hasBackButton: true)
                    Text("Instantly Pushed").font(.system(size: 8)).foregroundStyle(Color.navBlue)
                }
            }
        }
    }
}


struct NavDeepLinkExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Deep links and state restoration")
            Text(".onOpenURL receives external URLs when your app is opened from a link. Parse the URL into route values, then manipulate the NavigationPath to navigate directly to the destination — even multiple levels deep, instantly.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "Register URL scheme in Info.plist — CFBundleURLSchemes: [\"myapp\"]", color: .ndBlue)
                StepRow(number: 2, text: ".onOpenURL { url in } — fires when the app opens from a URL.", color: .ndBlue)
                StepRow(number: 3, text: "Parse URL → route values → set path. path.removeLast(path.count) first, then append.", color: .ndBlue)
                StepRow(number: 4, text: "path.codable — serialize to JSON. Restore with NavigationPath(codable:).", color: .ndBlue)
                StepRow(number: 5, text: "Scene phase .background → save path. .active → restore path for state restoration.", color: .ndBlue)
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

// MARK: - LESSON 8: Navigation Patterns & Pitfalls

struct NavPatternsVisual: View {
    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Coordinator Pattern", systemImage: "square.3.layers.3d")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.navBlue)

                

                VStack(spacing: 12) {
                    HStack(spacing: 10) {
                        VStack(spacing: 4) {
                            Text("Logic").font(.system(size: 8, weight: .bold))
                            RoundedRectangle(cornerRadius: 8).fill(Color.navBlue.opacity(0.1))
                                .frame(width: 100, height: 60)
                                .overlay(Text("Router\n@Observable").font(.system(size: 9)).multilineTextAlignment(.center))
                        }
                        Image(systemName: "arrow.right").foregroundStyle(Color.navBlue)
                        VStack(spacing: 4) {
                            Text("UI").font(.system(size: 8, weight: .bold))
                            NavScreenMock(title: "Views", color: .navBlue, isTop: true).frame(width: 100, height: 60)
                        }
                    }
                    
                    Text("Decoupling navigation logic from your SwiftUI views allows for better testing and cleaner code.")
                        .font(.system(size: 11)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                }
                .padding(12).background(Color(.secondarySystemBackground)).clipShape(RoundedRectangle(cornerRadius: 14))
            }
        }
    }
}

struct NavPatternsExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Navigation patterns and architecture")
            Text("Navigation bugs are among the most common in SwiftUI apps. Most stem from deprecated APIs, wrong structural placement, or not having a single source of truth for navigation state. A coordinator/router pattern solves all of these.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "Never use NavigationView — always NavigationStack or NavigationSplitView.", color: .ndBlue)
                StepRow(number: 2, text: "NavigationStack inside each tab, not outside TabView — or tab bar hides on push.", color: .ndBlue)
                StepRow(number: 3, text: ".navigationDestination on the NavigationStack, not inside List rows or ForEach.", color: .ndBlue)
                StepRow(number: 4, text: "Router/coordinator: @Observable class holding the path — centralises all navigation.", color: .ndBlue)
                StepRow(number: 5, text: "Push for drill-down. Modal (sheet) for new content, settings, destructive confirmation.", color: .ndBlue)
            }

            CalloutBox(style: .success, title: "The coordinator pattern", contentBody: "An @Observable AppRouter holds the NavigationPath, sheet binding, and any active alerts. Every view that needs to navigate receives the router via @Environment(AppRouter.self). Deep links, retap-to-root, and programmatic navigation all go through the router — one source of truth.")

            CodeBlock(code: """
// The minimal coordinator
@Observable
class Router {
    var path = NavigationPath()

    func push(_ route: Route) { path.append(route) }
    func popToRoot() { path.removeLast(path.count) }
}

// Wire up once at the root
@State private var router = Router()

NavigationStack(path: $router.path) {
    HomeView()
        .navigationDestination(for: Route.self) { route in
            switch route {
            case .detail(let item): DetailView(item: item)
            case .settings:         SettingsView()
            case .profile(let id):  ProfileView(id: id)
            }
        }
}
.environment(router)

// Any descendant can navigate
struct AnyChildView: View {
    @Environment(Router.self) var router

    var body: some View {
        Button("Go deep") {
            router.push(.detail(item))
        }
    }
}
""")
        }
    }
}
