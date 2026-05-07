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

// MARK: - App Color System
// Single source of truth for every colour used across the app.

extension Color {

    // ─────────────────────────────────────────────────────────────────
    // MARK: Semantic UI (cross-topic, state-indicating)
    // ─────────────────────────────────────────────────────────────────

    /// Success / confirmed / positive state
    static let appSuccess        = Color(hex: "#1B6B35")

    /// Success tint background
    static let appSuccessLight   = Color(hex: "#E8F5E9")

    /// Leaf/sheet accent (slightly lighter than appSuccess)
    static let appLeafGreen      = Color(hex: "#3B6D11")
    static let appLeafGreenLight = Color(hex: "#EAF3DE")

    /// Warning / amber state
    static let appWarning        = Color(hex: "#D97706")
    static let appWarningLight   = Color(hex: "#FFF9F0")
    static let appWarningMid     = Color(hex: "#FDE68A")
    static let appWarningDark    = Color(hex: "#BA7517")

    /// Amber-brown accent (slightly different from warning - more brown)
    static let appWarningBrown     = Color(hex: "#B45309")
    static let appWarningBrownLight = Color(hex: "#FFF8E1")

    /// Error / destructive state
    static let appError          = Color(hex: "#B91C1C")
    static let appErrorLight     = Color(hex: "#FEF2F2")

    // ─────────────────────────────────────────────────────────────────
    // MARK: Orange family
    // ─────────────────────────────────────────────────────────────────

    /// Main orange accent - used by Combine, Notifications, CustomShapes,
    ///   ScrollEffects, TextFields, AppIntents topics
    static let appOrange         = Color(hex: "#C2410C")
    static let appOrangeLight    = Color(hex: "#FFF7ED")

    /// Coral - slightly lighter/warmer than appOrange
    static let appCoral          = Color(hex: "#D85A30")

    /// Soft orange - gesture / illustration use
    static let appOrangeSoft     = Color(hex: "#F47C3E")
    static let appOrangeSoftLight = Color(hex: "#FFF4EE")

    // ─────────────────────────────────────────────────────────────────
    // MARK: Blue family
    // ─────────────────────────────────────────────────────────────────

    /// Deep navy blue - tv/timeline use
    static let appNavyBlue       = Color(hex: "#1E3A8A")
    static let appNavyBlueLight  = Color(hex: "#F0F4FE")

    /// Standard blue - main blue accent across most topics
    static let appBlue           = Color(hex: "#1D4ED8")
    static let appBlueLight      = Color(hex: "#EFF6FF")

    /// Periwinkle/SD blue - slightly more purple-leaning than appBlue
    static let appPeriwinkle     = Color(hex: "#3B5BDB")
    static let appPeriwinkleLight = Color(hex: "#F0F4FF")

    /// Nav/action blue - slightly more saturated blue for navigation bars
    static let appActionBlue     = Color(hex: "#2251CC")
    static let appActionBlueLight = Color(hex: "#EAF0FE")
    static let appBlueDark       = Color(hex: "#185FA5")

    /// Ocean/sky blue - light info colour
    static let appOceanBlue      = Color(hex: "#0369A1")
    static let appOceanBlueLight = Color(hex: "#F0F9FF")

    /// Cyan
    static let appCyan           = Color(hex: "#0891B2")

    // ─────────────────────────────────────────────────────────────────
    // MARK: Indigo family
    // ─────────────────────────────────────────────────────────────────

    /// Indigo - bright
    static let appIndigo         = Color(hex: "#4338CA")
    static let appIndigoLight    = Color(hex: "#EEF2FF")

    /// Indigo - muted/slate (SD topic)
    static let appIndigoSlate    = Color(hex: "#4C3BCF")
    static let appIndigoDark     = Color(hex: "#3730A3")

    // ─────────────────────────────────────────────────────────────────
    // MARK: Purple family
    // ─────────────────────────────────────────────────────────────────

    /// Periwinkle purple - button / animation contrast
    static let appPurpleSoft     = Color(hex: "#534AB7")
    static let appPurpleSoftLight = Color(hex: "#EEEDFE")

    /// Mid purple
    static let appPurpleMid      = Color(hex: "#6B3FA0")
    static let appPurpleMidLight = Color(hex: "#F3EFFE")

    /// Grape purple - main deep purple accent
    static let appPurple         = Color(hex: "#6D28D9")
    static let appPurpleLight    = Color(hex: "#F5F3FF")

    /// Dark grape purple
    static let appPurpleDark     = Color(hex: "#7E22CE")
    static let appPurpleDarkLight = Color(hex: "#FDF4FF")

    /// Violet - bright
    static let appViolet         = Color(hex: "#7C3AED")

    /// Deep indigo-purple
    static let appDeepPurple     = Color(hex: "#5B21B6")
    static let appDeepPurpleLight = Color(hex: "#F5F0FF")

    // ─────────────────────────────────────────────────────────────────
    // MARK: Pink / Rose family
    // ─────────────────────────────────────────────────────────────────

    /// Gesture / interaction pink
    static let appPink           = Color(hex: "#C0305A")
    static let appPinkLight      = Color(hex: "#FFF0F3")

    /// Animation pink - darker rose
    static let appRose           = Color(hex: "#993556")

    // ─────────────────────────────────────────────────────────────────
    // MARK: Green family
    // ─────────────────────────────────────────────────────────────────

    /// Mint / environment green - bright medium green
    static let appMintGreen      = Color(hex: "#0F6E3A")
    static let appMintGreenLight = Color(hex: "#F0FFF4")

    /// Forest green - mid-dark
    static let appForestGreen    = Color(hex: "#15803D")
    static let appForestGreenLight = Color(hex: "#F0FDF4")

    /// Emerald - bright saturated green
    static let appEmerald        = Color(hex: "#059669")

    /// Deep green - view modifier topic accent
    static let appDeepGreen      = Color(hex: "#166534")

    /// Teal
    static let appTeal           = Color(hex: "#0D9488")

    /// Animation teal - brighter
    static let appTealBright     = Color(hex: "#1D9E75")
    static let appTealDark       = Color(hex: "#0F6E56")

    /// Olive / lime green
    static let appOlive          = Color(hex: "#4D7C0F")

    // ─────────────────────────────────────────────────────────────────
    // MARK: Misc / one-off colours
    // ─────────────────────────────────────────────────────────────────

    /// Dark amber-brown (blend mode lighten accent)
    static let appBrownDark      = Color(hex: "#854F0B")

    /// Brick red (blend mode inversion accent)
    static let appBrick          = Color(hex: "#993C1D")

    /// Deep emerald (app use only)
    static let appDeepEmerald    = Color(hex: "#065F46")

    /// Crimson / rose red
    static let appCrimson        = Color(hex: "#BE123C")
    static let appRed            = Color(hex: "#DC2626")

    /// Fuchsia pink
    static let appFuchsia        = Color(hex: "#DB2777")
    static let appBurgundy       = Color(hex: "#9D174D")

    /// Lavender (bright purple - app)
    static let appLavender       = Color(hex: "#9333EA")

    /// Royal blue (app)
    static let appRoyalBlue      = Color(hex: "#2563EB")

    /// Sky blue (app)
    static let appSkyBlue        = Color(hex: "#0284C7")

    // ─────────────────────────────────────────────────────────────────
    // MARK: Mask gradient (MaskBaseGradient / maskBaseGradient)
    // ─────────────────────────────────────────────────────────────────
    // These five are used together as a single gradient - keep as a group.

    static let maskBlue          = Color(hex: "#B5D4F4")   // maskGradient[0]
    static let maskMint          = Color(hex: "#9FE1CB")   // maskGradient[1]
    static let maskAmber         = Color(hex: "#FAC775")   // maskGradient[2]
    static let maskPeach         = Color(hex: "#F5C4B3")   // maskGradient[3]
    static let maskLavender      = Color(hex: "#CECBF6")   // maskGradient[4]
}

// TODO: - Mask gradient helpers (replaces MaskBaseGradient struct + maskBaseGradient View extension)
extension LinearGradient {
    static let maskBase = LinearGradient(
        colors: [.maskBlue, .maskMint, .maskAmber, .maskPeach, .maskLavender],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
