//
//
//  5_NavigationSplitView.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `16/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 5: NavigationSplitView

struct NavSplitViewVisual: View {
    @State private var selectedStep = 0
    let steps = ["Two-Column", "Three-Column", "Adaptive"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("NavigationSplitView", systemImage: "rectangle.split.3x1.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.navBlue)

                // Tab Picker matching your established style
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
                    splitDiagram.padding(12)
                }
                .frame(maxWidth: .infinity).frame(height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .animation(.spring(response: 0.4), value: selectedStep)

                // Description mapping to NavSplitViewExplanation
                let descs = [
                    "Step 1 & 3: Sidebar selection drives the Detail view. Use List(selection: $selected) to bind data flow.",
                    "Step 2: Sidebar → Content → Detail. Adds a sub-list column between the sidebar and the final detail screen.",
                    "Step 5: On iPhone, the sidebar becomes the root of a NavigationStack automatically."
                ]
                
                Text(descs[selectedStep])
                    .font(.system(size: 12)).foregroundStyle(.secondary).lineSpacing(2)
            }
        }
    }

    @ViewBuilder
    private var splitDiagram: some View {
        switch selectedStep {
        case 0: // Two-Column
            HStack(spacing: 0) {
                // Sidebar Mock
                VStack(spacing: 4) {
                    Text("Sidebar").font(.system(size: 8, weight: .bold)).foregroundStyle(.secondary)
                    NavScreenMock(title: "Menu", color: .navBlue, isTop: true, items: ["Inbox", "Sent"])
                }
                .frame(width: 80)
                
                Image(systemName: "arrow.right").font(.system(size: 12)).foregroundStyle(.tertiary).padding(.horizontal, 8)
                
                // Detail Mock
                VStack(spacing: 4) {
                    Text("Detail").font(.system(size: 8, weight: .bold)).foregroundStyle(.secondary)
                    NavScreenMock(title: "Inbox", color: .navBlue, isTop: true)
                        .overlay(Text("Content").font(.system(size: 8)).foregroundStyle(.secondary))
                }
                .frame(maxWidth: .infinity)
            }

        case 1: // Three-Column
            HStack(spacing: 6) {
                VStack(spacing: 2) {
                    Text("Sidebar").font(.system(size: 7)).foregroundStyle(.secondary)
                    RoundedRectangle(cornerRadius: 4).fill(Color.navBlue.opacity(0.1)).frame(width: 40, height: 60)
                }
                Image(systemName: "chevron.right").font(.system(size: 8)).foregroundStyle(.tertiary)
                VStack(spacing: 2) {
                    Text("Content").font(.system(size: 7)).foregroundStyle(.secondary)
                    NavScreenMock(title: "List", color: .navBlue, isTop: true, items: ["Item A", "Item B"])
                        .frame(width: 70)
                }
                Image(systemName: "chevron.right").font(.system(size: 8)).foregroundStyle(.tertiary)
                VStack(spacing: 2) {
                    Text("Detail").font(.system(size: 7)).foregroundStyle(.secondary)
                    NavScreenMock(title: "Detail", color: .navBlue, isTop: true)
                }
            }

        default: // Adaptive/iPhone
            HStack(spacing: 20) {
                VStack(spacing: 4) {
                    Image(systemName: "ipad.landscape").font(.title3).foregroundStyle(.secondary)
                    Text("Split View").font(.system(size: 8))
                }
                
                VStack(spacing: 2) {
                    Image(systemName: "arrow.right.arrow.left").font(.system(size: 12)).foregroundStyle(Color.navBlue)
                    Text("Collapse").font(.system(size: 8, weight: .bold)).foregroundStyle(Color.navBlue)
                }
                
                VStack(spacing: 4) {
                    Image(systemName: "iphone").font(.title3).foregroundStyle(.secondary)
                    Text("Stack").font(.system(size: 8))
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
                StepRow(number: 1, text: "NavigationSplitView { sidebar } detail: { detail } — two columns.", color: .ndBlue)
                StepRow(number: 2, text: "Three-column: NavigationSplitView { sidebar } content: { list } detail: { detail }", color: .ndBlue)
                StepRow(number: 3, text: "List(selection: $selectedItem) — bind list selection to drive the detail column.", color: .ndBlue)
                StepRow(number: 4, text: ".navigationSplitViewStyle(.balanced / .prominentDetail) — control column size balance.", color: .ndBlue)
                StepRow(number: 5, text: "On iPhone compact width, automatically shows as a NavigationStack.", color: .ndBlue)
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

// MARK: - LESSON 6: Toolbar & Navigation Bar

struct NavToolbarVisual: View {
    @State private var selectedStep = 0
    let steps = ["Placements", "Searchable", "Appearance"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Toolbar & navigation bar", systemImage: "menubar.rectangle")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.navBlue)

                // Tab Picker matching your established style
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
                    toolbarDiagram.padding(12)
                }
                .frame(maxWidth: .infinity).frame(height: 160)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .animation(.spring(response: 0.4), value: selectedStep)

                // Descriptions mapping to NavToolbarExplanation
                let descs = [
                    "Steps 1-4: Use ToolbarItem(placement:) to position buttons at the Leading, Trailing, or BottomBar locations.",
                    "Step 5: .searchable(text:) adds the system-integrated search bar directly below the navigation title.",
                    "Step 6: Modifiers like .toolbarBackground and .toolbarColorScheme allow for deep visual customization."
                ]
                
                Text(descs[selectedStep])
                    .font(.system(size: 12)).foregroundStyle(.secondary).lineSpacing(2)
            }
        }
    }

    @ViewBuilder
    private var toolbarDiagram: some View {
        switch selectedStep {
        case 0: // Placements
            HStack(spacing: 12) {
                VStack(alignment: .leading, spacing: 5) {
                    navCodeChip(".navigationBarTrailing", color: .ndBlue)
                    navCodeChip(".navigationBarLeading", color: .ndBlue)
                    navCodeChip(".bottomBar", color: .ndBlue)
                }
                Image(systemName: "arrow.right").font(.system(size: 12)).foregroundStyle(.tertiary)
                
                ZStack(alignment: .top) {
                    NavScreenMock(title: "Toolbar", color: .navBlue, isTop: true)
                    
                    // Leading/Trailing Markers
                    HStack {
                        Circle().fill(Color.ndBlue).frame(width: 8, height: 8)
                        Spacer()
                        Circle().fill(Color.ndBlue).frame(width: 8, height: 8)
                    }
                    .padding(.horizontal, 8).padding(.top, 8)
                    
                    // Bottom Bar Marker
                    VStack {
                        Spacer()
                        RoundedRectangle(cornerRadius: 2).fill(Color.ndBlue).frame(width: 40, height: 6)
                            .padding(.bottom, 6)
                    }
                }
                .frame(width: 100, height: 120)
            }

        case 1: // Searchable
            VStack(spacing: 12) {
                navCodeChip(".searchable(text: $query)", color: .ndBlue)
                
                ZStack(alignment: .top) {
                    NavScreenMock(title: "Search", color: .navBlue, isTop: true)
                    
                    // Mock Search Bar
                    RoundedRectangle(cornerRadius: 6).fill(Color(.systemGray5))
                        .frame(width: 80, height: 14)
                        .overlay(
                            HStack {
                                Image(systemName: "magnifyingglass").font(.system(size: 6))
                                Text("Search").font(.system(size: 6))
                                Spacer()
                            }.padding(.horizontal, 6).foregroundStyle(.secondary)
                        )
                        .padding(.top, 25)
                }
                .frame(width: 100, height: 80)
            }

        default: // Appearance
            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    navCodeChip(".toolbarBackground", color: .ndBlue)
                    navCodeChip(".toolbarColorScheme", color: .ndBlue)
                }
                
                HStack(spacing: 12) {
                    // Dark Mode Mock
                    ZStack {
                        RoundedRectangle(cornerRadius: 8).fill(Color(.black))
                        Text("Dark Bar").font(.system(size: 8, weight: .bold)).foregroundStyle(.white)
                    }
                    .frame(width: 60, height: 40)
                    
                    // Material Mock
                    ZStack {
                        RoundedRectangle(cornerRadius: 8).fill(.ultraThinMaterial)
                        Text("Material").font(.system(size: 8, weight: .bold)).foregroundStyle(.primary)
                    }
                    .frame(width: 60, height: 40)
                }
            }
        }
    }
}
struct NavToolbarExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "Toolbar and navigation bar")
            Text(".toolbar { ToolbarItem(placement:) } adds buttons, pickers, and any view to the navigation bar or bottom toolbar. Different placements cover every position in the bar. .searchable adds the system search field.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "ToolbarItem(placement: .navigationBarTrailing) { Button/Label } — right side.", color: .ndBlue)
                StepRow(number: 2, text: "ToolbarItem(placement: .navigationBarLeading) — left side, after back button.", color: .ndBlue)
                StepRow(number: 3, text: "ToolbarItem(placement: .confirmationAction) — right, positive action (Save/Done).", color: .ndBlue)
                StepRow(number: 4, text: "ToolbarItem(placement: .bottomBar) — bottom toolbar bar.", color: .ndBlue)
                StepRow(number: 5, text: ".searchable(text: $query) — adds iOS system search bar below the navigation title.", color: .ndBlue)
                StepRow(number: 6, text: ".toolbarBackground(.visible, for: .navigationBar) — force background visible even at scroll top.", color: .ndBlue)
            }

            CalloutBox(style: .info, title: "ToolbarItem groups", contentBody: "ToolbarItemGroup(placement:) { } lets you put multiple items in one group — useful for a row of icon buttons on the trailing side. Within a group, items flow left to right.")

            CodeBlock(code: """
.toolbar {
    // Right side — positive action
    ToolbarItem(placement: .confirmationAction) {
        Button("Done") { dismiss() }
    }

    // Left side — negative action
    ToolbarItem(placement: .cancellationAction) {
        Button("Cancel") { dismiss() }
    }

    // Multiple buttons on trailing side
    ToolbarItemGroup(placement: .navigationBarTrailing) {
        Button(action: share) {
            Image(systemName: "square.and.arrow.up")
        }
        Button(action: addItem) {
            Image(systemName: "plus")
        }
    }

    // Bottom bar
    ToolbarItem(placement: .bottomBar) {
        Picker("Sort", selection: $sort) { ... }
    }
}

// Search
.searchable(text: $query, prompt: "Search items")
.onSubmit(of: .search) { performSearch() }
""")
        }
    }
}
