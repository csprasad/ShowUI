//
//
//  6_NavToolbar.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `09/05/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 6: Toolbar & Navigation Bar
struct NavToolbarVisual: View {
    @State private var selectedDemo = 0
    @State private var searchText   = ""
    @State private var sortOrder    = 0
    let demos = ["Toolbar items", "Search", "Appearance"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Toolbar & navigation bar", systemImage: "menubar.rectangle")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.appBlue)

                HStack(spacing: 8) {
                    ForEach(demos.indices, id: \.self) { i in
                        Button {
                            withAnimation(.spring(response: 0.3)) { selectedDemo = i }
                        } label: {
                            Text(demos[i])
                                .font(.system(size: 12, weight: selectedDemo == i ? .semibold : .regular))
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
                    // Toolbar placements live demo
                    NavigationStack {
                        List {
                            ForEach(NavDemoItem.samples.prefix(4)) { item in
                                HStack(spacing: 10) {
                                    Image(systemName: item.icon).foregroundStyle(item.color)
                                    Text(item.title)
                                }
                            }
                        }
                        .navigationTitle("Toolbar demo")
                        .navigationBarTitleDisplayMode(.inline)
                        .toolbar {
                            ToolbarItem(placement: .navigationBarLeading) {
                                Button { } label: {
                                    Label("Filter", systemImage: "line.3.horizontal.decrease.circle")
                                }
                            }
                            ToolbarItem(placement: .navigationBarTrailing) {
                                Button { } label: {
                                    Label("Add", systemImage: "plus.circle.fill")
                                        .foregroundStyle(Color.appBlue)
                                }
                            }
                            ToolbarItem(placement: .bottomBar) {
                                Picker("Sort", selection: $sortOrder) {
                                    Text("A-Z").tag(0)
                                    Text("Recent").tag(1)
                                    Text("Size").tag(2)
                                }
                                .pickerStyle(.segmented)
                                .frame(width: 200)
                            }
                        }
                    }
                    .frame(height: 210)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(.systemFill), lineWidth: 0.5))

                case 1:
                    // Searchable
                    NavigationStack {
                        List {
                            ForEach(NavDemoItem.samples.filter {
                                searchText.isEmpty || $0.title.localizedCaseInsensitiveContains(searchText)
                            }) { item in
                                HStack(spacing: 10) {
                                    Image(systemName: item.icon).foregroundStyle(item.color)
                                    VStack(alignment: .leading) {
                                        Text(item.title).font(.system(size: 13))
                                        Text(item.subtitle).font(.system(size: 11)).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        .navigationTitle("Search demo")
                        .navigationBarTitleDisplayMode(.large)
                        .searchable(text: $searchText, prompt: "Search topics")
                    }
                    .frame(height: 230)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(.systemFill), lineWidth: 0.5))

                default:
                    // Appearance modifiers
                    VStack(spacing: 8) {
                        let mods: [(String, String)] = [
                            (".toolbarBackground(.visible, for: .navigationBar)", "Force background even at top"),
                            (".toolbarBackground(.regularMaterial, for: .navigationBar)", "Custom material"),
                            (".toolbarColorScheme(.dark, for: .navigationBar)", "Dark nav bar"),
                            (".navigationBarBackButtonHidden(true)", "Hide back button"),
                            (".toolbar(.hidden, for: .navigationBar)", "Hide nav bar entirely"),
                            (".navigationTitle(\"Title\")", "Set the title"),
                            (".searchable(text: $query)", "Add search bar"),
                            (".tint(color)", "Tint all bar buttons"),
                        ]
                        ForEach(mods, id: \.0) { code, desc in
                            HStack(spacing: 8) {
                                Text(code).font(.system(size: 8, design: .monospaced)).foregroundStyle(Color.appBlue)
                                Spacer()
                                Text(desc).font(.system(size: 9)).foregroundStyle(.secondary).multilineTextAlignment(.trailing)
                            }
                            .padding(7).background(Color.appBlueLight.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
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
                StepRow(number: 1, text: "ToolbarItem(placement: .navigationBarTrailing) { Button/Label } — right side.", color: .appBlue)
                StepRow(number: 2, text: "ToolbarItem(placement: .navigationBarLeading) — left side, after back button.", color: .appBlue)
                StepRow(number: 3, text: "ToolbarItem(placement: .confirmationAction) — right, positive action (Save/Done).", color: .appBlue)
                StepRow(number: 4, text: "ToolbarItem(placement: .bottomBar) — bottom toolbar bar.", color: .appBlue)
                StepRow(number: 5, text: ".searchable(text: $query) — adds iOS system search bar below the navigation title.", color: .appBlue)
                StepRow(number: 6, text: ".toolbarBackground(.visible, for: .navigationBar) — force background visible even at scroll top.", color: .appBlue)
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
