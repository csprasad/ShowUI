//
//  FilterChip.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct FilterChip: View {
    let text: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 15)
                .padding(.vertical, 9)
                .background {
                    Capsule()
                        .fill(isSelected ? Color.primary : Color.primary.opacity(0.055))
                }
                .foregroundStyle(isSelected ? Color(.systemBackground) : Color.primary)
                .overlay {
                    Capsule()
                        .strokeBorder(isSelected ? Color.clear : Color.primary.opacity(0.07), lineWidth: 1)
                }
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}
