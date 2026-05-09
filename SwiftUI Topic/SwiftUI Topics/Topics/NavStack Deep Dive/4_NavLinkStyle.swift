//
//
//  4_NavLinkStyle.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `09/05/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 4: NavigationLink Styles
struct NavLinkStylesVisual: View {
    @State private var selectedDemo = 0
    @State private var showingModal = false
    let demos = ["In List rows", "Button style", "Value-driven"]
    let items = NavDemoItem.samples

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("NavigationLink styles", systemImage: "link.circle.fill")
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
                    // In List
                    NavigationStack {
                        List {
                            Section("NavigationLink in List") {
                                ForEach(items.prefix(3)) { item in
                                    NavigationLink(value: item) {
                                        HStack(spacing: 10) {
                                            Image(systemName: item.icon)
                                                .font(.system(size: 15)).foregroundStyle(item.color).frame(width: 24)
                                            VStack(alignment: .leading) {
                                                Text(item.title).font(.system(size: 13, weight: .medium))
                                                Text(item.subtitle).font(.system(size: 11)).foregroundStyle(.secondary)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                        .navigationTitle("List links")
                        .navigationBarTitleDisplayMode(.inline)
                        .navigationDestination(for: NavDemoItem.self) { item in
                            NavMockScreen(title: item.title, subtitle: item.subtitle, color: item.color, depth: 1)
                                .navigationTitle(item.title).navigationBarTitleDisplayMode(.inline)
                        }
                    }
                    .frame(height: 190)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(.systemFill), lineWidth: 0.5))

                case 1:
                    // Button / custom appearances
                    NavigationStack {
                        VStack(spacing: 10) {
                            // Standard link looks like a button
                            NavigationLink(value: items[0]) {
                                Text("Standard NavigationLink")
                                    .foregroundStyle(Color.appBlue)
                                    .frame(maxWidth: .infinity)
                            }
                            .buttonStyle(.plain)

                            // Full custom label
                            NavigationLink(value: items[1]) {
                                HStack(spacing: 12) {
                                    Image(systemName: items[1].icon)
                                        .font(.system(size: 20)).foregroundStyle(.white)
                                        .frame(width: 44, height: 44).background(items[1].color).clipShape(RoundedRectangle(cornerRadius: 10))
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text("Custom label view").font(.system(size: 14, weight: .semibold))
                                        Text("Any content inside").font(.system(size: 11)).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right").font(.system(size: 12)).foregroundStyle(.secondary)
                                }
                                .padding(10).background(Color(.systemFill)).clipShape(RoundedRectangle(cornerRadius: 12))
                            }
                            .buttonStyle(.plain)

                            // Card style
                            NavigationLink(value: items[2]) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 14).fill(LinearGradient(colors: [items[2].color, items[2].color.opacity(0.7)], startPoint: .topLeading, endPoint: .bottomTrailing))
                                    VStack(spacing: 4) {
                                        Image(systemName: items[2].icon).font(.system(size: 24)).foregroundStyle(.white)
                                        Text(items[2].title).font(.system(size: 14, weight: .bold)).foregroundStyle(.white)
                                    }
                                }
                                .frame(height: 70)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 12)
                        .navigationTitle("Custom links")
                        .navigationBarTitleDisplayMode(.inline)
                        .navigationDestination(for: NavDemoItem.self) { item in
                            NavMockScreen(title: item.title, subtitle: item.subtitle, color: item.color, depth: 1)
                                .navigationTitle(item.title).navigationBarTitleDisplayMode(.inline)
                        }
                    }
                    .frame(height: 220)
                    .clipShape(RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color(.systemFill), lineWidth: 0.5))

                default:
                    // Value-driven variants explained
                    VStack(spacing: 8) {
                        variantRow("NavigationLink(value:) { label }",
                                   desc: "Modern — push value, destination defined separately",
                                   good: true)
                        variantRow("NavigationLink(\"Title\") { DestView() }",
                                   desc: "Legacy — destination inside the link — avoid in lists",
                                   good: false)
                        variantRow("NavigationLink(\"Title\", value: value)",
                                   desc: "Short form — title string + value",
                                   good: true)
                        variantRow("NavigationLink(isActive: $flag) { DestView() }",
                                   desc: "Bool-driven — deprecated iOS 16, use path instead",
                                   good: false)

                        HStack(spacing: 6) {
                            Image(systemName: "checkmark.circle.fill").font(.system(size: 12)).foregroundStyle(Color.formGreen)
                            Text("Prefer value: form — it separates label from destination and works with NavigationPath.")
                                .font(.system(size: 11)).foregroundStyle(.secondary)
                        }
                        .padding(8).background(Color(hex: "#E1F5EE")).clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
    }

    func variantRow(_ code: String, desc: String, good: Bool) -> some View {
        HStack(alignment: .top, spacing: 8) {
            Image(systemName: good ? "checkmark.circle.fill" : "xmark.circle.fill")
                .font(.system(size: 12)).foregroundStyle(good ? Color.formGreen : Color.animCoral).padding(.top, 1)
            VStack(alignment: .leading, spacing: 2) {
                Text(code).font(.system(size: 9, design: .monospaced)).foregroundStyle(good ? Color.formGreen : Color.animCoral)
                Text(desc).font(.system(size: 10)).foregroundStyle(.secondary)
            }
        }
        .padding(8)
        .background(good ? Color(hex: "#E1F5EE") : Color(hex: "#FCEBEB"))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

struct NavLinkStylesExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "NavigationLink — all the forms")
            Text("NavigationLink is the primary trigger for navigation. The modern value-driven form decouples the label from the destination. Inside List, it automatically shows the disclosure chevron. Outside List, the label is fully custom.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "NavigationLink(value: item) { label } — push any Hashable value, show matching destination.", color: .appBlue)
                StepRow(number: 2, text: "Inside List: automatically shows chevron. Outside List: no default styling — label is fully yours.", color: .appBlue)
                StepRow(number: 3, text: ".buttonStyle(.plain) on a NavigationLink outside a List — remove the default blue tint.", color: .appBlue)
                StepRow(number: 4, text: "NavigationLink(\"String\", value: value) — shorthand string label version.", color: .appBlue)
                StepRow(number: 5, text: "Avoid legacy NavigationLink { destination } { label } — performance issues in long lists.", color: .appBlue)
            }

            CalloutBox(style: .warning, title: "Legacy NavigationLink in lists is slow", contentBody: "NavigationLink { DestinationView() } { label } eagerly evaluates the destination view — even for offscreen cells. In a list of 1000 items, all 1000 destination views are created. The value: form is lazy — destination only created on navigation.")

            CodeBlock(code: """
// ✓ Modern — lazy, performant
NavigationLink(value: item) {
    ItemRow(item: item)
}

// ✓ Short form
NavigationLink("Open detail", value: item)

// ✓ Custom card outside list
NavigationLink(value: item) {
    CardView(item: item)
}
.buttonStyle(.plain)  // remove blue highlight

// ✗ Legacy — avoid in long lists
NavigationLink {
    ItemDetail(item: item)  // eagerly evaluated!
} label: {
    ItemRow(item: item)
}
""")
        }
    }
}

