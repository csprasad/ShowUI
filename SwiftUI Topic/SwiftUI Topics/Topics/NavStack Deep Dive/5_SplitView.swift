import SwiftUI

// MARK: - LESSON 5: NavigationSplitView

struct NavSplitViewVisual: View {
    @State private var selectedCategory: String? = "Swift"
    @State private var selectedItem: NavDemoItem? = nil
    @State private var selectedDemo = 0
    let demos = ["Two-column", "Three-column", "Column visibility"]

    let categories = ["Swift", "SwiftUI", "Combine", "CoreData"]
    let itemsByCategory: [String: [NavDemoItem]] = [
        "Swift":    [NavDemoItem.samples[0]],
        "SwiftUI":  [NavDemoItem.samples[1]],
        "Combine":  [NavDemoItem.samples[2]],
        "CoreData": [NavDemoItem.samples[3], NavDemoItem.samples[4]],
    ]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("NavigationSplitView", systemImage: "rectangle.split.3x1.fill")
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
                    // Two-column split
                    NavigationSplitView {
                        List(selection: $selectedCategory) {
                            ForEach(categories, id: \.self) { cat in
                                Label(cat, systemImage: "folder.fill")
                                    .tag(cat)
                            }
                        }
                        .navigationTitle("Categories")
                        .navigationBarTitleDisplayMode(.inline)
                    } detail: {
                        if let cat = selectedCategory,
                           let items = itemsByCategory[cat] {
                            List(items) { item in
                                HStack(spacing: 10) {
                                    Image(systemName: item.icon).foregroundStyle(item.color)
                                    Text(item.title).font(.system(size: 13))
                                }
                            }
                            .navigationTitle(cat)
                            .navigationBarTitleDisplayMode(.inline)
                        } else {
                            Text("Select a category").foregroundStyle(.secondary)
                        }
                    }
                    .frame(height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(.systemFill), lineWidth: 0.5))

                case 1:
                    // Three-column
                    NavigationSplitView {
                        // Sidebar
                        List(selection: $selectedCategory) {
                            ForEach(categories, id: \.self) { cat in
                                Text(cat).tag(cat)
                            }
                        }
                        .navigationTitle("Sidebar")
                        .navigationBarTitleDisplayMode(.inline)
                    } content: {
                        // Middle column
                        if let cat = selectedCategory,
                           let items = itemsByCategory[cat] {
                            List(items, selection: $selectedItem) { item in
                                Text(item.title).tag(item)
                            }
                            .navigationTitle(cat)
                            .navigationBarTitleDisplayMode(.inline)
                        } else {
                            Text("Select from sidebar")
                                .foregroundStyle(.secondary)
                                .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                    } detail: {
                        // Detail
                        if let item = selectedItem {
                            NavMockScreen(title: item.title, subtitle: item.subtitle, color: item.color)
                                .navigationTitle(item.title)
                                .navigationBarTitleDisplayMode(.inline)
                        } else {
                            Text("Select an item").foregroundStyle(.secondary)
                        }
                    }
                    .frame(height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(.systemFill), lineWidth: 0.5))

                default:
                    // Column visibility
                    VStack(spacing: 8) {
                        let rules: [(icon: String, text: String, detail: String)] = [
                            ("ipad.landscape",      ".automatic",          "System chooses — sidebar on iPad, stack on iPhone"),
                            ("rectangle.split.2x1", ".all",                "All columns visible (iPad landscape)"),
                            ("rectangle",           ".detailOnly",         "Only detail column — fullscreen on compact"),
                            ("sidebar.leading",      "preferredCompact…",   "Controls column shown on compact width"),
                            ("arrow.up.left.and.arrow.down.right", "columnVisibility binding", "Control which column shows"),
                        ]
                        ForEach(rules, id: \.text) { r in
                            HStack(spacing: 8) {
                                Image(systemName: r.icon).font(.system(size: 13)).foregroundStyle(Color.appBlue).frame(width: 22)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(r.text).font(.system(size: 11, weight: .semibold))
                                    Text(r.detail).font(.system(size: 10)).foregroundStyle(.secondary)
                                }
                            }
                            .padding(8).background(Color.appBlueLight.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        HStack(spacing: 6) {
                            Image(systemName: "ipad").font(.system(size: 12)).foregroundStyle(Color.appBlue)
                            Text("NavigationSplitView shines on iPad. On iPhone compact width, it automatically collapses to a stack.")
                                .font(.system(size: 11)).foregroundStyle(.secondary)
                        }
                        .padding(8).background(Color.appBlueLight).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }
}

struct NavSplitViewExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "NavigationSplitView")
            Text("NavigationSplitView creates a multi-column layout — two or three columns — ideal for iPad. On iPhone, it automatically collapses to a single-stack navigation. The sidebar selection drives the content, which drives the detail.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)
            
            VStack(spacing: 12) {
                StepRow(number: 1, text: "NavigationSplitView { sidebar } detail: { detail } — two columns.", color: .appBlue)
                StepRow(number: 2, text: "Three-column: NavigationSplitView { sidebar } content: { list } detail: { detail }", color: .appBlue)
                StepRow(number: 3, text: "List(selection: $selectedItem) — bind list selection to drive the detail column.", color: .appBlue)
                StepRow(number: 4, text: ".navigationSplitViewStyle(.balanced / .prominentDetail) — control column size balance.", color: .appBlue)
                StepRow(number: 5, text: "On iPhone compact width, automatically shows as a NavigationStack.", color: .appBlue)
            }
            
            CalloutBox(style: .success, title: "Selection binding drives content", contentBody: "List(selection: $selectedItem) binds the list to an optional selection. When the user taps a row, selectedItem becomes that row's value. The detail column reads selectedItem and shows the appropriate view. This is the correct data flow.")
            
            CodeBlock(code: """
@State private var selectedUser: User? = nil

NavigationSplitView {
    // Sidebar / master list
    List(users, selection: $selectedUser) { user in
        UserRow(user: user)
            .tag(user)         // tag must match selection type
    }
    .navigationTitle("Users")
} detail: {
    // Detail column
    if let user = selectedUser {
        UserDetail(user: user)
            .navigationTitle(user.name)
    } else {
        Text("Select a user")
            .foregroundStyle(.secondary)
    }
}
// iPhone: auto collapses to stack
// iPad: shows sidebar + detail side by side
""")
        }
    }
}
