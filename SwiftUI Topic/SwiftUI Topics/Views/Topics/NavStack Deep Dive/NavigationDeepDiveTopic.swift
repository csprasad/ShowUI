//
//
//  NavigationDeepDiveTopic.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `16/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - NavigationStack Deep Dive Topic
struct NavigationDeepDiveTopic: TopicProtocol {
    let id          = UUID()
    let title       = "NavigationStack Deep Dive"
    let subtitle    = "Typed paths, deep links, split view, programmatic navigation and patterns"
    let icon        = "arrow.right.square.fill"
    let color       = Color(hex: "#EFF6FF")
    let accentColor = Color(hex: "#1D4ED8")
    let tag         = "Navigation"

    @MainActor
    var lessons: [AnyLesson] {
        NavigationDeepDiveLessons.all.map { AnyLesson($0) }
    }
}

enum NavigationDeepDiveLessons {
    @MainActor
    static let all: [any LessonProtocol] = [
        NDLesson(number: 1, title: "NavigationStack basics",       subtitle: "Root view, push/pop, navigationTitle, toolbar, back button",           icon: "arrow.right.square.fill",         visual: AnyView(NaviStackBasicsVisual()),     explanation: AnyView(NaviStackBasicsExplanation())),
        NDLesson(number: 2, title: "navigationDestination",        subtitle: "Typed destinations — value-driven navigation, one destination per type", icon: "arrow.triangle.turn.up.right.circle.fill", visual: AnyView(NavDestinationVisual()), explanation: AnyView(NavDestinationExplanation())),
        NDLesson(number: 3, title: "NavigationPath",               subtitle: "Programmatic path — push, pop, deep link, back to root",               icon: "point.3.connected.trianglepath.dotted", visual: AnyView(NaviPathVisual()),        explanation: AnyView(NaviPathExplanation())),
        NDLesson(number: 4, title: "NavigationLink styles",        subtitle: "List row links, button links, isActive, value-driven variants",         icon: "link.circle.fill",                visual: AnyView(NavLinkStylesVisual()),      explanation: AnyView(NavLinkStylesExplanation())),
        NDLesson(number: 5, title: "NavigationSplitView",          subtitle: "Two and three-column split — sidebar, content, detail for iPad",        icon: "rectangle.split.3x1.fill",        visual: AnyView(NavSplitViewVisual()),       explanation: AnyView(NavSplitViewExplanation())),
        NDLesson(number: 6, title: "Toolbar & navigation bar",     subtitle: "ToolbarItem placements, back button, large title, search, inline",      icon: "menubar.rectangle",               visual: AnyView(NavToolbarVisual()),         explanation: AnyView(NavToolbarExplanation())),
        NDLesson(number: 7, title: "Deep links & state restore",   subtitle: "URL schemes, onOpenURL, encoding NavigationPath to JSON",               icon: "link.badge.plus",                 visual: AnyView(NavDeepLinkVisual()),        explanation: AnyView(NavDeepLinkExplanation())),
        NDLesson(number: 8, title: "Navigation patterns",          subtitle: "Common mistakes, modals vs push, coordinator pattern, best practices",  icon: "exclamationmark.triangle.fill",   visual: AnyView(NavPatternsVisual()),        explanation: AnyView(NavPatternsExplanation())),
    ]
}

struct NDLesson: LessonProtocol {
    let id          = UUID()
    let number:     Int
    let title:      String
    let subtitle:   String
    let icon:       String
    let visual:     AnyView
    let explanation: AnyView
}

extension Color {
    static let ndBlue      = Color(hex: "#1D4ED8")
    static let ndBlueLight = Color(hex: "#EFF6FF")
    static let ndIndigo    = Color(hex: "#3730A3")
}

// MARK: - Shared nav demo data
struct NavDemoItem: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let subtitle: String
    let icon: String
    let color: Color
}

extension NavDemoItem {
    static let samples: [NavDemoItem] = [
        NavDemoItem(title: "Swift",      subtitle: "The programming language",  icon: "swift",              color: Color(hex: "#F05138")),
        NavDemoItem(title: "SwiftUI",    subtitle: "Declarative UI framework",  icon: "rectangle.3.group", color: Color(hex: "#1D4ED8")),
        NavDemoItem(title: "Combine",    subtitle: "Reactive programming",      icon: "arrow.triangle.2.circlepath", color: Color(hex: "#0F766E")),
        NavDemoItem(title: "CoreData",   subtitle: "Persistence framework",     icon: "cylinder.split.1x2",color: Color(hex: "#7C3AED")),
        NavDemoItem(title: "CloudKit",   subtitle: "Cloud storage",             icon: "cloud.fill",        color: Color(hex: "#0891B2")),
    ]
}

// Reusable mock nav screen
struct NavMockScreen: View {
    let title: String
    let subtitle: String
    let color: Color
    var depth: Int = 0

    var body: some View {
        ZStack {
            color.opacity(0.06).ignoresSafeArea()
            VStack(spacing: 12) {
                Image(systemName: "arrow.right.square.fill")
                    .font(.system(size: 36)).foregroundStyle(color)
                Text(title).font(.system(size: 18, weight: .bold))
                Text(subtitle).font(.system(size: 13)).foregroundStyle(.secondary).multilineTextAlignment(.center)
                if depth > 0 {
                    Text("Depth: \(depth)")
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(color)
                        .padding(.horizontal, 10).padding(.vertical, 4)
                        .background(color.opacity(0.1)).clipShape(Capsule())
                }
            }
            .padding()
        }
    }
}
