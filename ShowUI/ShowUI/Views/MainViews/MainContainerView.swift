//
//  MainContainerView.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

private enum AppTab: Hashable {
    case explore
    case saved
    case progress
    case search
}

struct MainContainerView: View {
    @State private var selectedTab: AppTab = .explore
    @StateObject private var learningStore = LearningStore()

    var body: some View {
        TabView(selection: $selectedTab) {
            Tab("Explore", systemImage: "square.grid.2x2.fill", value: .explore) {
                NavigationStack {
                    HomeView()
                }
            }

            Tab("Saved", systemImage: "bookmark.fill", value: .saved) {
                NavigationStack {
                    BookmarksView()
                }
            }

            Tab("Progress", systemImage: "chart.bar.xaxis", value: .progress) {
                NavigationStack {
                    LearningProgressView()
                }
            }

            Tab(value: .search, role: .search) {
                NavigationStack {
                    SearchView()
                }
            }
        }
        .tint(.accentColor)
        .environmentObject(learningStore)
    }
}
