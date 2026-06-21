//
//  Theme.swift
//  MenuBuilder
//
//  Light-theme-first design tokens — the single source of truth for spacing,
//  radius, and color. Views compose from this ramp; no magic numbers in `body`.
//

import SwiftUI

/// 4pt spacing scale. Every stack `spacing:` and `padding(_:)` reads off this —
/// gaps are tokens, never literals. This is the "focus on spacing and gaps".
enum Space {
    static let xxs: CGFloat = 2
    static let xs: CGFloat = 4
    static let sm: CGFloat = 8
    static let md: CGFloat = 12
    static let lg: CGFloat = 16
    static let xl: CGFloat = 24
    static let xxl: CGFloat = 32
    static let huge: CGFloat = 48
}

enum Radius {
    static let sm: CGFloat = 6
    static let md: CGFloat = 12
    static let lg: CGFloat = 20
}

/// Warm, paper-forward light palette suited to printed-menu aesthetics.
enum Palette {
    static let surface = Color(red: 0.95, green: 0.94, blue: 0.92) // app backdrop
    static let canvas = Color.white                                // the "paper"
    static let ink = Color(red: 0.11, green: 0.11, blue: 0.12)
    static let inkSecondary = Color(red: 0.44, green: 0.43, blue: 0.46)
    static let hairline = Color(red: 0.86, green: 0.85, blue: 0.82)
    static let accent = Color(red: 0.80, green: 0.28, blue: 0.16)  // terracotta
}

#Preview("Spacing scale", traits: .sizeThatFitsLayout) {
    let steps: [(String, CGFloat)] = [
        ("xxs", Space.xxs), ("xs", Space.xs), ("sm", Space.sm), ("md", Space.md),
        ("lg", Space.lg), ("xl", Space.xl), ("xxl", Space.xxl), ("huge", Space.huge),
    ]
    return VStack(alignment: .leading, spacing: Space.sm) {
        ForEach(steps, id: \.0) { name, value in
            HStack(spacing: Space.md) {
                Text(name).font(.caption.monospaced())
                    .frame(width: 44, alignment: .leading)
                RoundedRectangle(cornerRadius: 2)
                    .fill(Palette.accent)
                    .frame(width: value, height: 16)
                Text("\(Int(value))")
                    .font(.caption2).foregroundStyle(Palette.inkSecondary)
            }
        }
    }
    .padding(Space.xl)
    .background(Palette.surface)
}
