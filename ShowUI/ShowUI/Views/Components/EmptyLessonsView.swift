//
//  EmptyLessonsView.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct EmptyLessonsView: View {
    var body: some View {
        ContentUnavailableView(
            "Lessons are on the way",
            systemImage: "books.vertical",
            description: Text("This topic is part of the library. Interactive lessons will be added here.")
        )
        .frame(maxWidth: .infinity, minHeight: 220)
    }
}
