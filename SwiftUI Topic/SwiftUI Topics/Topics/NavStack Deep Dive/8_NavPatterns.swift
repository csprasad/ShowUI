//
//
//  8_NavPatterns.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `09/05/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 8: Navigation Patterns & Pitfalls
struct NavPatternsVisual: View {
    @State private var selectedDemo = 0
    let demos = ["Common mistakes", "Push vs modal", "Coordinator"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Navigation patterns", systemImage: "exclamationmark.triangle.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appBlue)

                HStack(spacing: 8) {
                    ForEach(demos.indices, id: \.self) { i in
                        Button {
                            withAnimation(.spring(response: 0.3)) { selectedDemo = i }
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
                    VStack(spacing: 8) {
                        mistakeCard(bad: true,
                                    title: "NavigationView (deprecated)",
                                    code: "NavigationView { content }",
                                    fix: "Use NavigationStack or NavigationSplitView")
                        mistakeCard(bad: true,
                                    title: "NavigationStack outside TabView",
                                    code: "NavigationStack { TabView { } }",
                                    fix: "NavigationStack inside each tab")
                        mistakeCard(bad: true,
                                    title: "Legacy NavigationLink in lists",
                                    code: "NavigationLink { DestView() } label: { row }",
                                    fix: "NavigationLink(value: item) — lazy destination")
                        mistakeCard(bad: true,
                                    title: ".navigationDestination inside ForEach",
                                    code: "ForEach(items) { item in\n  row.navigationDestination(for:) }",
                                    fix: "Define .navigationDestination on the NavigationStack")
                        mistakeCard(bad: false,
                                    title: "Correct structure",
                                    code: "NavigationStack(path: $path) {\n  List { NavigationLink(value:) }\n  .navigationDestination(for: Item.self) { }\n}",
                                    fix: "✓ One destination per type at stack level")
                    }

                case 1:
                    // Push vs modal guide
                    VStack(spacing: 10) {
                        HStack(spacing: 10) {
                            decisionCard(
                                icon: "arrow.right.square.fill",
                                title: "Push (NavigationLink)",
                                color: .appBlue,
                                uses: ["Detail of selected item", "Drilling into a record", "Sequential steps in same context", "Browse hierarchy"]
                            )
                            decisionCard(
                                icon: "rectangle.bottomhalf.inset.filled",
                                title: "Modal (sheet)",
                                color: Color(hex: "#7C3AED"),
                                uses: ["New document / compose", "Settings / preferences", "Authentication", "Confirm destructive action"]
                            )
                        }

                        HStack(spacing: 6) {
                            Image(systemName: "info.circle.fill").font(.system(size: 12)).foregroundStyle(Color.appBlue)
                            Text("Rule of thumb: if the user is drilling into a record, push. If they're creating something new or making a decision, modal.")
                                .font(.system(size: 11)).foregroundStyle(.secondary)
                        }
                        .padding(8).background(Color.appBlueLight).clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                default:
                    // Coordinator concept
                    VStack(spacing: 8) {
                        Text("Centralise navigation in an @Observable coordinator").font(.system(size: 11, weight: .semibold)).foregroundStyle(.secondary)

                        codeBlock("""
@Observable
class AppRouter {
    var path = NavigationPath()
    var sheet: SheetRoute? = nil
    var alert: AlertRoute? = nil

    func push(_ route: Route) {
        path.append(route)
    }
    func pop()   { path.removeLast() }
    func root()  { path.removeLast(path.count) }

    func present(_ sheet: SheetRoute) {
        self.sheet = sheet
    }
}

// Inject at root
@State private var router = AppRouter()

NavigationStack(path: $router.path) {
    RootView()
        .navigationDestination(for: Route.self) { route in
            routeView(route)
        }
}
.sheet(item: $router.sheet) { sheet in
    sheetView(sheet)
}
.environment(router)
""")

                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill").font(.system(size: 12)).foregroundStyle(Color.formGreen)
                            Text("A router/coordinator centralises all navigation logic — easier to deep link, unit test, and reason about.")
                                .font(.system(size: 11)).foregroundStyle(.secondary)
                        }
                        .padding(8).background(Color(hex: "#E1F5EE")).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }

    func mistakeCard(bad: Bool, title: String, code: String, fix: String) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: bad ? "xmark.circle.fill" : "checkmark.circle.fill")
                .font(.system(size: 13)).foregroundStyle(bad ? Color.animCoral : Color.formGreen).padding(.top, 1)
            VStack(alignment: .leading, spacing: 3) {
                Text(title).font(.system(size: 11, weight: .semibold))
                Text(code).font(.system(size: 8, design: .monospaced)).foregroundStyle(bad ? Color.animCoral : Color.formGreen)
                if bad {
                    HStack(spacing: 3) {
                        Image(systemName: "arrow.right").font(.system(size: 9)).foregroundStyle(Color.appBlue)
                        Text(fix).font(.system(size: 10)).foregroundStyle(Color.appBlue)
                    }
                }
            }
        }
        .padding(8)
        .background(bad ? Color(hex: "#FCEBEB") : Color(hex: "#E1F5EE"))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    func decisionCard(icon: String, title: String, color: Color, uses: [String]) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon).font(.system(size: 14)).foregroundStyle(color)
                Text(title).font(.system(size: 11, weight: .semibold)).foregroundStyle(color)
            }
            VStack(alignment: .leading, spacing: 4) {
                ForEach(uses, id: \.self) { use in
                    HStack(alignment: .top, spacing: 4) {
                        Text("·").foregroundStyle(color)
                        Text(use).font(.system(size: 10)).foregroundStyle(.secondary)
                    }
                }
            }
        }
        .padding(10).background(color.opacity(0.07)).clipShape(RoundedRectangle(cornerRadius: 10))
        .frame(maxWidth: .infinity, alignment: .topLeading)
    }

    func codeBlock(_ text: String) -> some View {
        Text(text).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appBlue)
            .padding(10).background(Color.appBlueLight).clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct NavPatternsExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Navigation patterns and architecture")
            Text("Navigation bugs are among the most common in SwiftUI apps. Most stem from deprecated APIs, wrong structural placement, or not having a single source of truth for navigation state. A coordinator/router pattern solves all of these.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "Never use NavigationView — always NavigationStack or NavigationSplitView.", color: .appBlue)
                StepRow(number: 2, text: "NavigationStack inside each tab, not outside TabView — or tab bar hides on push.", color: .appBlue)
                StepRow(number: 3, text: ".navigationDestination on the NavigationStack, not inside List rows or ForEach.", color: .appBlue)
                StepRow(number: 4, text: "Router/coordinator: @Observable class holding the path — centralises all navigation.", color: .appBlue)
                StepRow(number: 5, text: "Push for drill-down. Modal (sheet) for new content, settings, destructive confirmation.", color: .appBlue)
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

