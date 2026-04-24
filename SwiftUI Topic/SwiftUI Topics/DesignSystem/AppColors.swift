//
//
//  AppColors.swift
//  SwiftUI Topics
//
/// Created by `C S Prasad` on `24/04/26`
///
/// ### Social
/// `Instagram` : ``@csprasad.ios`` • `X` : ``@csprasad_ios`` • `Github` : ``@csprasad``
///

import SwiftUI

// AppColors.swift — one file, your entire colour system
extension Color {

    // MARK: - Semantic UI colours (used cross-topic)
    static let appSuccess   = Color(hex: "#15803D")  // formGreen equivalent
    static let appError     = Color(hex: "#DC2626")  // animCoral equivalent
    static let appWarning   = Color(hex: "#D97706")  // amber — currently ntAmber leaking cross-topic
    static let appInfo      = Color(hex: "#1D4ED8")

    // MARK: - Topic accent palette
    // These are the building blocks. Each topic picks one pair: accent + light.
    // No topic-prefixed duplicates — just reference these directly.
    static let paletteOrange       = Color(hex: "#C2410C")
    static let paletteOrangeLight  = Color(hex: "#FFF7ED")
    static let paletteAmber        = Color(hex: "#D97706")
    static let paletteAmberLight   = Color(hex: "#FFFBF0")
    static let paletteBlue         = Color(hex: "#1D4ED8")
    static let paletteBlueLight    = Color(hex: "#EFF6FF")
    static let paletteNavyBlue     = Color(hex: "#0369A1")
    static let paletteNavyLight    = Color(hex: "#F0F7FF")
    static let paletteCyan         = Color(hex: "#0891B2")
    static let paletteTeal         = Color(hex: "#0D9488")
    static let paletteGreen        = Color(hex: "#059669")
    static let paletteGreenLight   = Color(hex: "#F0FDF4")
    static let paletteForestGreen  = Color(hex: "#15803D")
    static let paletteMint         = Color(hex: "#4ADE80") // not
    static let palettePurple       = Color(hex: "#6D28D9")
    static let palettePurpleLight  = Color(hex: "#F5F3FF")
    static let paletteViolet       = Color(hex: "#7C3AED")
    static let paletteDeepPurple   = Color(hex: "#5B21B6")
    static let paletteDeepPurpleLight = Color(hex: "#F5F0FF")
    static let paletteIndigo       = Color(hex: "#3730A3")
}
