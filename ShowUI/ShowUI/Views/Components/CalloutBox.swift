//
//  CalloutBox.swift
//  ShowUI
//
/// Created by `C S Prasad` on `17/12/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

struct CalloutBox: View {
    enum Style { case danger, success, info, warning }

    let style: Style
    let title: String
    let contentBody: String

    private var accentColor: Color {
        switch style {
        case .danger:  return Color(hex: "#DC4545")
        case .success: return Color(hex: "#16845B")
        case .info:    return Color(hex: "#2876C7")
        case .warning: return Color(hex: "#A96A12")
        }
    }

    private var symbol: String {
        switch style {
        case .danger: return "exclamationmark.octagon.fill"
        case .success: return "checkmark.circle.fill"
        case .info: return "info.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        }
    }

    var body: some View {
        HStack(alignment: .top, spacing: 11) {
            Image(systemName: symbol)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(accentColor)
                .padding(.top, 1)

            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.primary)
                Text(contentBody)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineSpacing(3)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(accentColor.opacity(0.09), in: RoundedRectangle(cornerRadius: 14, style: .continuous))
        .overlay(alignment: .leading) {
            RoundedRectangle(cornerRadius: 2)
                .fill(accentColor.opacity(0.7))
                .frame(width: 3)
                .padding(.vertical, 10)
        }
    }
}
