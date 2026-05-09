//
//
//  2_NavDestination.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `09/05/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 2: navigationDestination
struct NavDestinationVisual: View {
    @State private var selectedDemo = 0
    let demos = ["Value-driven push", "Multiple types", "Typed path"]
    let items = NavDemoItem.samples

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("navigationDestination", systemImage: "arrow.triangle.turn.up.right.circle.fill")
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
                    // Value-driven navigation
                    NavigationStack {
                        List(items) { item in
                            NavigationLink(value: item) {
                                HStack(spacing: 10) {
                                    Image(systemName: item.icon)
                                        .font(.system(size: 16))
                                        .foregroundStyle(item.color)
                                        .frame(width: 28)
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(item.title).font(.system(size: 14, weight: .medium))
                                        Text(item.subtitle).font(.system(size: 11)).foregroundStyle(.secondary)
                                    }
                                }
                            }
                        }
                        .navigationTitle("Topics")
                        .navigationBarTitleDisplayMode(.inline)
                        .navigationDestination(for: NavDemoItem.self) { item in
                            NavMockScreen(title: item.title, subtitle: item.subtitle, color: item.color, depth: 1)
                                .navigationTitle(item.title)
                                .navigationBarTitleDisplayMode(.inline)
                        }
                    }
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(.systemFill), lineWidth: 0.5))

                case 1:
                    // Multiple destination types
                    VStack(spacing: 8) {
                        let rules: [(icon: String, type: String, desc: String)] = [
                            ("1.circle.fill",     "Int destination",          "navigationDestination(for: Int.self)"),
                            ("textformat.abc",    "String destination",       "navigationDestination(for: String.self)"),
                            ("person.fill",       "User destination",         "navigationDestination(for: User.self)"),
                            ("cart.fill",         "Product destination",      "navigationDestination(for: Product.self)"),
                        ]
                        ForEach(rules, id: \.type) { r in
                            HStack(spacing: 8) {
                                Image(systemName: r.icon).font(.system(size: 14)).foregroundStyle(Color.appBlue).frame(width: 20)
                                VStack(alignment: .leading, spacing: 1) {
                                    Text(r.type).font(.system(size: 11, weight: .semibold))
                                    Text(r.desc).font(.system(size: 9, design: .monospaced)).foregroundStyle(.secondary)
                                }
                            }
                            .padding(8).background(Color.appBlueLight.opacity(0.5)).clipShape(RoundedRectangle(cornerRadius: 8))
                        }

                        HStack(spacing: 6) {
                            Image(systemName: "info.circle.fill").font(.system(size: 12)).foregroundStyle(Color.appBlue)
                            Text("One .navigationDestination per Hashable type. Multiple types work side by side in one stack.")
                                .font(.system(size: 11)).foregroundStyle(.secondary)
                        }
                        .padding(8).background(Color.appBlueLight).clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                default:
                    // Architecture diagram
                    VStack(spacing: 8) {
                        archBlock("NavigationStack {", color: .appBlue, indent: 0)
                        archBlock("  List { NavigationLink(value: item) { row } }", color: .appBlue, indent: 1)
                        archBlock("}", color: .appBlue, indent: 0)
                        archBlock(".navigationDestination(for: Item.self) { item in", color: .appForestGreen, indent: 0)
                        archBlock("    ItemDetailView(item: item)", color: .appForestGreen, indent: 1)
                        archBlock("}", color: .appForestGreen, indent: 0)

                        Divider()

                        VStack(alignment: .leading, spacing: 5) {
                            ruleRow(good: true,  text: "Destination defined ONCE — on NavigationStack, not on each link")
                            ruleRow(good: true,  text: "Value is Hashable — works for enums, structs, any Hashable type")
                            ruleRow(good: false, text: "Don't put destination inside ForEach or List — define at stack level")
                            ruleRow(good: false, text: "Don't use the value: NavigationLink without a matching destination")
                        }
                    }
                }
            }
        }
    }

    func archBlock(_ text: String, color: Color, indent: Int) -> some View {
        HStack(spacing: 0) {
            Text(String(repeating: "  ", count: indent))
                .font(.system(size: 9, design: .monospaced))
            Text(text)
                .font(.system(size: 9, design: .monospaced))
                .foregroundStyle(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 1)
    }

    func ruleRow(good: Bool, text: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: good ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 11)).foregroundStyle(good ? Color.formGreen : Color.animCoral)
            Text(text).font(.system(size: 10)).foregroundStyle(.secondary)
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
                StepRow(number: 1, text: "NavigationLink(value: item) { label } — push by value. The item must be Hashable.", color: .appBlue)
                StepRow(number: 2, text: ".navigationDestination(for: Item.self) { item in DestinationView(item) } — define once on the stack.", color: .appBlue)
                StepRow(number: 3, text: "Multiple types: add multiple .navigationDestination modifiers — one per Hashable type.", color: .appBlue)
                StepRow(number: 4, text: "Enums work great: enum Route: Hashable { case detail(Item), settings, profile }", color: .appBlue)
                StepRow(number: 5, text: "Destination defined at the NavigationStack level — not inside List or ForEach.", color: .appBlue)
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

