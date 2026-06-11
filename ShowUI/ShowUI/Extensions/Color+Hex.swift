//
//
//  Color+Hex.swift
//  ShowUI
//
/// Created by `C S Prasad` on `19/02/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// MARK: - Creates a Color from a hex string.
///
/// Supports 3, 6, or 8-digit hex formats:
/// - 3 digits: RGB (e.g., "F0A" → #FF00AA)
/// - 6 digits: RRGGBB (e.g., "FF00AA")
/// - 8 digits: AARRGGBB (e.g., "80FF00AA")
///
/// Non-alphanumeric characters (like `#`) are automatically trimmed.
/// Invalid or unsupported formats fall back to opaque black.
///
/// - Parameter hex: The hex color string to parse
///
extension Color {
    public init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3:
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6:
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8:
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
