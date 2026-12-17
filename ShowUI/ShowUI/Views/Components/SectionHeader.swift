//
//  SectionHeader.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct SectionHeader: View {
    let text: String

    var body: some View {
        Text(text)
            .font(.title3.weight(.bold))
            .tracking(-0.3)
            .foregroundStyle(.primary)
            .padding(.bottom, 2)
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}
