import AppKit
import SwiftUI

/// Colors and shapes from design/DESIGN.md.
enum Theme {
    static let canvas = dynamic(light: 0xFFFFFF, dark: 0x0F1012)
    static let subtle = dynamic(light: 0xF9FAFB, dark: 0x191B1F)
    static let border = dynamic(light: 0xE5E7EB, dark: 0x2C2F36)
    static let ink = dynamic(light: 0x000000, dark: 0xFFFFFF)
    static let muted = dynamic(light: 0x6B7280, dark: 0x9CA3AF)
    static let accent = dynamic(light: 0x0E95EE, dark: 0x27C9F5)
    static let danger = dynamic(light: 0xC0262D, dark: 0xFF6B70)

    private static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(
            nsColor: NSColor(name: nil) { appearance in
                let value = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua ? dark : light
                return NSColor(
                    srgbRed: CGFloat(value >> 16 & 0xFF) / 255,
                    green: CGFloat(value >> 8 & 0xFF) / 255,
                    blue: CGFloat(value & 0xFF) / 255,
                    alpha: 1
                )
            })
    }
}

/// Pill buttons: one solid style for the main action, outlined for the rest.
struct PillButtonStyle: ButtonStyle {
    var filled = false
    var height: CGFloat = 36

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(filled ? Theme.canvas : Theme.ink)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(filled ? Theme.ink : configuration.isPressed ? Theme.border : Theme.canvas, in: Capsule(style: .circular))
            .overlay(Capsule(style: .circular).strokeBorder(filled ? .clear : Theme.border))
            .opacity(configuration.isPressed && filled ? 0.7 : 1)
            .contentShape(Capsule())
    }
}
