//
//
//  3_NavigationPath.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `16/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - LESSON 3: NavigationPath

struct NaviPathVisual: View {
    @State private var selectedStep = 0
    let steps = ["Array State", "Persistence", "Deep Link"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("Path Manipulation", systemImage: "list.bullet.indent")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.navBlue)

                // Diagram
                ZStack {
                    Color(.secondarySystemBackground)
                    pathLogicDiagram.padding(12)
                }
                .frame(height: 140).clipShape(RoundedRectangle(cornerRadius: 14))

                let descs = [
                    "NavigationPath is an array. path.append() adds to the end; path.removeLast() pops from the end.",
                    "The path can be encoded to JSON. This allows you to restore the user's exact location after a crash or restart.",
                    "Deep linking works by replacing the entire array at once, bypassing the need for sequential 'taps'."
                ]
                Text(descs[selectedStep]).font(.system(size: 12)).foregroundStyle(.secondary)
            }
        }
    }

    @ViewBuilder
    private var pathLogicDiagram: some View {
        HStack(spacing: 10) {
            // Visual Array
            VStack(spacing: 2) {
                ForEach((0...2).reversed(), id: \.self) { i in
                    RoundedRectangle(cornerRadius: 4)
                        .fill(i == 0 ? Color.navBlue : Color.navBlue.opacity(0.3))
                        .frame(width: 80, height: 20)
                        .overlay(Text("Index \(i)").font(.system(size: 8, design: .monospaced)).foregroundStyle(i == 0 ? .white : .primary))
                }
            }
            Image(systemName: "arrow.left.and.right").foregroundStyle(.tertiary)
            VStack(alignment: .leading, spacing: 5) {
                navCodeChip("path.append(item)")
                navCodeChip("path.removeLast()")
                navCodeChip("path = NavigationPath()")
            }
        }
    }
}

struct NaviPathExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "NavigationPath — programmatic navigation")
            Text("NavigationPath is a type-erased stack of Hashable values. Binding it to NavigationStack gives full programmatic control: push values, pop to root, deep link from a URL, and even serialize/restore the path across app launches.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "@State var path = NavigationPath() — declare at the view that owns navigation.", color: .ndBlue)
                StepRow(number: 2, text: "NavigationStack(path: $path) { } — bind path to the stack.", color: .ndBlue)
                StepRow(number: 3, text: "path.append(value) — push any Hashable value. Stack shows the matching destination.", color: .ndBlue)
                StepRow(number: 4, text: "path.removeLast(path.count) — pop back to root. path.removeLast() — pop one.", color: .ndBlue)
                StepRow(number: 5, text: "NavigationPath is Codable — encode to JSON for deep link restoration and state saving.", color: .ndBlue)
            }

            CalloutBox(style: .success, title: "Deep links via path manipulation", contentBody: "When an app receives a deep link URL, decode it into a sequence of route values and set path to that sequence. NavigationStack immediately shows the correct destination without animating through intermediate screens.")

            CodeBlock(code: """
@State private var path = NavigationPath()

NavigationStack(path: $path) {
    RootView()
        .navigationDestination(for: Item.self) { item in
            ItemDetail(item: item)
        }
}

// Push — navigate programmatically
path.append(selectedItem)

// Pop one level
path.removeLast()

// Pop to root
path.removeLast(path.count)

// Deep link — set multiple levels at once
.onOpenURL { url in
    let route = parseURL(url)    // decode URL to values
    path = NavigationPath(route) // set all at once
}

// Serialize for state restoration
let data = try? JSONEncoder().encode(path.codable)
UserDefaults.standard.set(data, forKey: "navPath")
""")
        }
    }
}

// MARK: - LESSON 4: NavigationLink Styles

struct NavLinkStylesVisual: View {
    @State private var selectedStep = 0
    let steps = ["List Row", "Custom Card", "Variants"]

    var body: some View {
        VisualCard {
            VStack(alignment: .leading, spacing: 16) {
                Label("NavigationLink — all the forms", systemImage: "link.circle.fill")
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
                    styleDiagram.padding(12)
                }
                .frame(maxWidth: .infinity).frame(height: 150)
                .clipShape(RoundedRectangle(cornerRadius: 14))
                .animation(.spring(response: 0.4), value: selectedStep)

                // Description mapping to NavLinkStylesExplanation steps
                let descs = [
                    "Step 2: Inside a List, SwiftUI automatically adds the disclosure chevron (›) to the trailing edge of the row.",
                    "Step 2 & 3: Outside a List, the link has no default styling. You can build fully custom cards with .buttonStyle(.plain).",
                    "Step 1 & 4: Prefer the value-driven form. It separates the label from the destination for better performance."
                ]
                
                Text(descs[selectedStep])
                    .font(.system(size: 12)).foregroundStyle(.secondary).lineSpacing(2)
            }
        }
    }

    @ViewBuilder
    private var styleDiagram: some View {
        switch selectedStep {
        case 0: // List Row
            HStack(spacing: 15) {
                VStack(alignment: .leading, spacing: 5) {
                    navCodeChip("List {")
                    navCodeChip("  NavigationLink(value:)")
                    navCodeChip("}")
                }
                Image(systemName: "arrow.right").font(.system(size: 12)).foregroundStyle(.tertiary)
                NavScreenMock(title: "List View", color: .navBlue, isTop: true, items: ["Row Item ›", "Row Item ›"])
            }

        case 1: // Custom Card
            HStack(spacing: 15) {
                VStack(alignment: .leading, spacing: 5) {
                    navCodeChip("NavigationLink {")
                    navCodeChip("  CardView()")
                    navCodeChip("}")
                    navCodeChip(".buttonStyle(.plain)", color: .animCoral)
                }
                Image(systemName: "arrow.right").font(.system(size: 12)).foregroundStyle(.tertiary)
                VStack(spacing: 4) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 8).fill(Color.navBlue)
                        VStack(spacing: 2) {
                            Image(systemName: "sparkles").font(.system(size: 14)).foregroundStyle(.white)
                            Text("Custom Card").font(.system(size: 8, weight: .bold)).foregroundStyle(.white)
                        }
                    }
                    .frame(width: 80, height: 60)
                    Text("No Chevron").font(.system(size: 8)).foregroundStyle(.secondary)
                }
            }

        default: // Variants
            VStack(spacing: 8) {
                HStack(spacing: 10) {
                    variantChip("value: item", color: .ndBlue, icon: "checkmark.circle.fill")
                    Image(systemName: "arrow.left.and.right").font(.system(size: 10)).foregroundStyle(.tertiary)
                    variantChip("Dest { }", color: .animCoral, icon: "xmark.circle.fill")
                }
                Text("Step 5: Avoid eager destination creation in Lists").font(.system(size: 9)).foregroundStyle(.tertiary)
                
                HStack(spacing: 6) {
                    navCodeChip("NavigationLink(\"Title\", value: item)")
                }
            }
        }
    }
    
    private func variantChip(_ text: String, color: Color, icon: String) -> some View {
        HStack(spacing: 4) {
            Image(systemName: icon).font(.system(size: 8))
            Text(text).font(.system(size: 9, design: .monospaced))
        }
        .padding(.horizontal, 8).padding(.vertical, 4)
        .background(color.opacity(0.1)).foregroundStyle(color)
        .clipShape(Capsule())
    }
}
struct NavLinkStylesExplanation: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            SectionHeader(text: "NavigationLink — all the forms")
            Text("NavigationLink is the primary trigger for navigation. The modern value-driven form decouples the label from the destination. Inside List, it automatically shows the disclosure chevron. Outside List, the label is fully custom.")
                .font(.system(size: 15)).foregroundStyle(.secondary).lineSpacing(4)

            VStack(spacing: 12) {
                StepRow(number: 1, text: "NavigationLink(value: item) { label } — push any Hashable value, show matching destination.", color: .ndBlue)
                StepRow(number: 2, text: "Inside List: automatically shows chevron. Outside List: no default styling — label is fully yours.", color: .ndBlue)
                StepRow(number: 3, text: ".buttonStyle(.plain) on a NavigationLink outside a List — remove the default blue tint.", color: .ndBlue)
                StepRow(number: 4, text: "NavigationLink(\"String\", value: value) — shorthand string label version.", color: .ndBlue)
                StepRow(number: 5, text: "Avoid legacy NavigationLink { destination } { label } — performance issues in long lists.", color: .ndBlue)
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
