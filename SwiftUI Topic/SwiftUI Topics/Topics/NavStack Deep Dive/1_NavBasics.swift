import SwiftUI

// MARK: - LESSON 1: NavigationStack Basics

struct NavStackBasicsVisual: View {
    @State private var selectedDemo = 0
    let demos = ["Push / pop", "Title styles", "Toolbar basics"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("NavigationStack basics", systemImage: "arrow.right.square.fill")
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
                    // Live push/pop demo
                    NavigationStack {
                        List {
                            NavigationLink("Go to Detail A") {
                                NavMockScreen(title: "Detail A", subtitle: "Pushed from root", color: .appBlue, depth: 1)
                                    .navigationTitle("Detail A")
                                    .navigationBarTitleDisplayMode(.inline)
                                    .toolbar {
                                        ToolbarItem(placement: .confirmationAction) {
                                            NavigationLink("Deeper") {
                                                NavMockScreen(title: "Detail A2", subtitle: "Level 2 — swipe or tap ← to pop", color: .appIndigo, depth: 2)
                                                    .navigationTitle("Level 2")
                                                    .navigationBarTitleDisplayMode(.inline)
                                            }
                                        }
                                    }
                            }
                            NavigationLink("Go to Detail B") {
                                NavMockScreen(title: "Detail B", subtitle: "Another destination", color: Color(hex: "#0F766E"), depth: 1)
                                    .navigationTitle("Detail B")
                                    .navigationBarTitleDisplayMode(.inline)
                            }
                            NavigationLink("Go to Detail C") {
                                NavMockScreen(title: "Detail C", subtitle: "Third destination", color: Color(hex: "#7C3AED"), depth: 1)
                                    .navigationTitle("Detail C")
                                    .navigationBarTitleDisplayMode(.inline)
                            }
                        }
                        .navigationTitle("Root")
                        .navigationBarTitleDisplayMode(.inline)
                    }
                    .frame(height: 200)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(.systemFill), lineWidth: 0.5))

                case 1:
                    // Title styles
                    VStack(spacing: 8) {
                        ForEach([
                            ("large", ".large — default, collapses on scroll"),
                            ("inline", ".inline — centred title, compact"),
                            ("automatic", ".automatic — inherits from parent"),
                        ], id: \.0) { mode, desc in
                            HStack(spacing: 8) {
                                Text(".\(mode)").font(.system(size: 10, design: .monospaced)).foregroundStyle(Color.appBlue)
                                    .padding(.horizontal, 8).padding(.vertical, 4).background(Color.appBlueLight).clipShape(Capsule())
                                Text(desc).font(.system(size: 11)).foregroundStyle(.secondary)
                            }
                        }

                        NavigationStack {
                            List { ForEach(1...4, id: \.self) { Text("Row \($0)") } }
                                .navigationTitle("Large title")
                        }
                        .frame(height: 120)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color(.systemFill), lineWidth: 0.5))
                    }

                default:
                    // Toolbar placement
                    VStack(spacing: 8) {
                        let placements: [(String, String)] = [
                            (".navigationBarLeading", "Left side — trailing to back button"),
                            (".navigationBarTrailing", "Right side — most common"),
                            (".confirmationAction", "Right — positive action (Done/Save)"),
                            (".cancellationAction", "Left — negative action (Cancel)"),
                            (".bottomBar", "Bottom toolbar bar"),
                            (".status", "Centre bottom — status message"),
                        ]
                        ForEach(placements, id: \.0) { code, desc in
                            HStack(spacing: 8) {
                                Text(code).font(.system(size: 9, design: .monospaced)).foregroundStyle(Color.appBlue)
                                    .frame(width: 130, alignment: .leading)
                                Text(desc).font(.system(size: 10)).foregroundStyle(.secondary)
                            }
                            .padding(6).background(Color.appBlueLight.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }
            }
        }
    }
}

struct NavStackBasicsExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "NavigationStack")
            Text("NavigationStack manages a push/pop navigation hierarchy. Each pushed view goes on top of the stack. The user navigates back with the system back button or swipe gesture. NavigationLink triggers the push.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "NavigationStack { RootView() } — wrap root in a stack. It shows the navigation bar automatically.", color: .appBlue)
                StepRow(number: 2, text: ".navigationTitle(\"Title\") on the root and every pushed view to set the title.", color: .appBlue)
                StepRow(number: 3, text: ".navigationBarTitleDisplayMode(.large / .inline) — large collapses on scroll; inline stays compact.", color: .appBlue)
                StepRow(number: 4, text: "ToolbarItem(placement:) inside .toolbar { } — adds buttons to the navigation bar.", color: .appBlue)
                StepRow(number: 5, text: "NavigationStack replaces NavigationView — always prefer NavigationStack on iOS 16+.", color: .appBlue)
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
