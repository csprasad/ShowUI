//
//
//  1_NaviStackBasics.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `16/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 1: NavigationStack Basics

struct NaviStackBasicsVisual: View {
    @State private var selectedStep = 0
    let steps = ["Structure", "Push", "Pop"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("NavigationStack basics", systemImage: "arrow.right.square.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.navBlue)

                // Tab Picker matching your production design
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

                // Interactive Diagram Area using NavScreenMock
                ZStack {
                    Color(.secondarySystemBackground)
                    stepDiagram.padding(12)
                }
                .frame(maxWidth: .infinity).frame(height: 140)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .animation(.spring(response: 0.4), value: selectedStep)

                // Descriptions aligned with your StepRow points
                let descs = [
                    "Step 1 & 2: Wrap your root in NavigationStack. Use .navigationTitle inside the content to set the bar text.",
                    "Step 4: NavigationLink triggers the push. SwiftUI automatically manages the stack depth and transitions.",
                    "Step 5: Tapping the auto-generated back button pops the top view, returning you to the previous state."
                ]
                
                Text(descs[selectedStep])
                    .font(.system(size: 12)).foregroundStyle(.secondary).lineSpacing(2)
            }
        }
    }

    @ViewBuilder
    private var stepDiagram: some View {
        switch selectedStep {
        case 0: // Structure
            HStack(alignment: .center, spacing: 14) {
                NavScreenMock(title: "Root", color: .navBlue, isTop: true, items: ["Item A", "Item B"])
                VStack(alignment: .leading, spacing: 5) {
                    navCodeChip("NavigationStack { }")
                    navCodeChip(".navigationTitle(\"Root\")")
                }
            }

        case 1: // Push
            HStack(spacing: 8) {
                NavScreenMock(title: "Root", color: .navBlue, isTop: false, items: ["Item A ›", "Item B"])
                Image(systemName: "arrow.right").font(.system(size: 12)).foregroundStyle(.secondary)
                NavScreenMock(title: "Detail", color: .navBlue, isTop: true, hasBackButton: true)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Depth: 2").font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.navBlue)
                    Text("Pushing...").font(.system(size: 8)).foregroundStyle(.secondary)
                }
            }

        default: // Pop
            HStack(spacing: 8) {
                NavScreenMock(title: "Root", color: .navBlue, isTop: true, items: ["Item A", "Item B"])
                Image(systemName: "arrow.left").font(.system(size: 12)).foregroundStyle(.secondary)
                NavScreenMock(title: "Detail", color: Color(.systemGray4), isTop: false, hasBackButton: true)
                    .opacity(0.3)
                Text("Popping").font(.system(size: 8)).foregroundStyle(.tertiary)
            }
        }
    }
}

struct NaviStackBasicsExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "NavigationStack")
            Text("NavigationStack manages a push/pop navigation hierarchy. Each pushed view goes on top of the stack. The user navigates back with the system back button or swipe gesture. NavigationLink triggers the push.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "NavigationStack { RootView() } — wrap root in a stack. It shows the navigation bar automatically.", color: .ndBlue)
                StepRow(number: 2, text: ".navigationTitle(\"Title\") on the root and every pushed view to set the title.", color: .ndBlue)
                StepRow(number: 3, text: ".navigationBarTitleDisplayMode(.large / .inline) — large collapses on scroll; inline stays compact.", color: .ndBlue)
                StepRow(number: 4, text: "ToolbarItem(placement:) inside .toolbar { } — adds buttons to the navigation bar.", color: .ndBlue)
                StepRow(number: 5, text: "NavigationStack replaces NavigationView — always prefer NavigationStack on iOS 16+.", color: .ndBlue)
            }

            CalloutBox(style: .warning, title: "NavigationView is deprecated", contentBody: "NavigationView (the pre-iOS 16 API) has known bugs on iPad and multiple-column layouts. Always use NavigationStack or NavigationSplitView for new code. NavigationView is deprecated in iOS 16+.")

            CodeBlock(code: """
NavigationStack {
    List(items) { item in
        NavigationLink(item.title) {
            DetailView(item: item)
                .navigationTitle(item.title)
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Edit") { /* … */ }
                    }
                }
        }
    }
    .navigationTitle("Items")
    .toolbar {
        ToolbarItem(placement: .navigationBarTrailing) {
            Button(action: addItem) {
                Label("Add", systemImage: "plus")
            }
        }
    }
}
""")
        }
    }
}

// MARK: - LESSON 2: navigationDestination

struct NavDestinationVisual: View {
    @State private var selectedStep = 0
    let steps = ["Eager vs Lazy", "Type Registry", "Multiple Flows"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("The Navigation Engine", systemImage: "cpu.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.navBlue)

                HStack(spacing: 8) {
                    ForEach(steps.indices, id: \.self) { i in
                        Button { withAnimation { selectedStep = i } } label: {
                            Text(steps[i]).font(.system(size: 11))
                                .frame(maxWidth: .infinity).padding(.vertical, 7)
                                .background(selectedStep == i ? Color.navBlueLight : Color(.systemFill))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                        }
                    }
                }

                ZStack {
                    Color(.secondarySystemBackground)
                    engineDiagram.padding(12)
                }
                .frame(height: 160).clipShape(RoundedRectangle(cornerRadius: 14))

                let descs = [
                    "Eager links create 1000 views for 1000 rows instantly. Lazy value-links create 0 views until the moment you tap.",
                    "The Stack maintains a 'Registry'. When a value is pushed, it scans for a matching .navigationDestination(for:).",
                    "You can chain multiple types. The engine routes 'User' values to Profile and 'Post' values to Feed automatically."
                ]
                Text(descs[selectedStep]).font(.system(size: 12)).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var engineDiagram: some View {
        switch selectedStep {
        case 0: // Eager vs Lazy
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Text("Eager").font(.system(size: 8, weight: .bold)).foregroundStyle(Color.animCoral)
                    RoundedRectangle(cornerRadius: 4).stroke(Color.animCoral, lineWidth: 1)
                        .frame(width: 60, height: 80)
                        .overlay(Text("1000\nViews").font(.system(size: 10)).multilineTextAlignment(.center))
                }
                Image(systemName: "arrow.right").foregroundStyle(.tertiary)
                VStack(spacing: 4) {
                    Text("Lazy").font(.system(size: 8, weight: .bold)).foregroundStyle(Color.formGreen)
                    RoundedRectangle(cornerRadius: 4).stroke(Color.formGreen, lineWidth: 1)
                        .frame(width: 60, height: 80)
                        .overlay(Text("0\nViews").font(.system(size: 10)).multilineTextAlignment(.center))
                }
            }
        default: // Registry
            
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 4) {
                    navCodeChip("value: User()", color: .ndBlue)
                    navCodeChip("value: Int()", color: .ndBlue)
                }
                Image(systemName: "magnifyingglass.circle.fill").font(.title2).foregroundStyle(.secondary)
                VStack(alignment: .leading, spacing: 4) {
                    navCodeChip("for: User.self", color: .formGreen)
                    navCodeChip("for: Int.self", color: .formGreen)
                }
            }
        }
    }
}

struct NavDestinationExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: ".navigationDestination — typed routing")
            Text(".navigationDestination(for:) decouples navigation from the destination view. Instead of embedding the destination inside each NavigationLink, you declare one destination per type and all links of that type use it automatically.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "NavigationLink(value: item) { label } — push by value. The item must be Hashable.", color: .ndBlue)
                StepRow(number: 2, text: ".navigationDestination(for: Item.self) { item in DestinationView(item) } — define once on the stack.", color: .ndBlue)
                StepRow(number: 3, text: "Multiple types: add multiple .navigationDestination modifiers — one per Hashable type.", color: .ndBlue)
                StepRow(number: 4, text: "Enums work great: enum Route: Hashable { case detail(Item), settings, profile }", color: .ndBlue)
                StepRow(number: 5, text: "Destination defined at the NavigationStack level — not inside List or ForEach.", color: .ndBlue)
            }

            CalloutBox(style: .success, title: "Value-driven nav is better", contentBody: "NavigationLink(value:) + navigationDestination is the modern, correct approach. The old NavigationLink { destination } { label } form lazily evaluates the destination — known to cause performance issues and unexpected behaviour in lists.")

            CodeBlock(code: """
// ✓ Modern value-driven navigation
NavigationStack {
    List(items) { item in
        NavigationLink(value: item) {
            ItemRow(item: item)       // label only, no destination
        }
    }
    .navigationDestination(for: Item.self) { item in
        ItemDetail(item: item)        // declared once here
    }
}

// Multiple destination types
NavigationStack {
    rootView
        .navigationDestination(for: UserProfile.self) { profile in
            ProfileView(profile: profile)
        }
        .navigationDestination(for: Post.self) { post in
            PostView(post: post)
        }
        .navigationDestination(for: Int.self) { id in
            ItemById(id: id)
        }
}
""")
        }
    }
}
