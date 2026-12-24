import AppKit
import SwiftUI

/// Colors and shapes from design/DESIGN.md: a remote made of graphite, or of aluminium in light mode.
enum Theme {
    static let canvas = dynamic(light: 0xECECF0, dark: 0x1C1C1E)
    static let surface = dynamic(light: 0xFFFFFF, dark: 0x2C2C2E)
    static let raised = dynamic(light: 0xE4E4E9, dark: 0x48484A)
    static let line = dynamic(light: 0xD4D4DA, dark: 0x3A3A3C)
    static let ink = dynamic(light: 0x1C1C1E, dark: 0xF2F2F7)
    static let muted = dynamic(light: 0x5F5F66, dark: 0x98989F)
    /// Fill of the main button. Text on it is always `onAccent`.
    static let accent = dynamic(light: 0xF0A93B, dark: 0xF0A93B)
    static let onAccent = dynamic(light: 0x1C1C1E, dark: 0x1C1C1E)
    /// The accent as a thin mark, darker on the light background to stay visible.
    static let mark = dynamic(light: 0x9A6200, dark: 0xF0A93B)
    static let success = dynamic(light: 0x1E8E3E, dark: 0x30D158)
    static let danger = dynamic(light: 0xC0262D, dark: 0xFF6B70)
    static let dangerSurface = dynamic(light: 0xFCE4E4, dark: 0x3A2224)
    static let dangerInk = dynamic(light: 0x7F151B, dark: 0xFFD9DA)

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

extension Appearance {
    /// `nil` follows macOS.
    var appKit: NSAppearance? {
        switch self {
        case .system: nil
        case .light: NSAppearance(named: .aqua)
        case .dark: NSAppearance(named: .darkAqua)
        }
    }
}

/// One key of the remote: a filled shape that darkens or lightens while pressed.
struct KeyButtonStyle<Outline: Shape>: ButtonStyle {
    var shape: Outline
    var width: CGFloat?
    var height: CGFloat
    var fill = Theme.surface
    var text = Theme.ink

    func makeBody(configuration: Configuration) -> some View {
        Key(configuration: configuration, style: self)
    }

    private struct Key: View {
        @Environment(\.isEnabled) private var isEnabled
        let configuration: ButtonStyleConfiguration
        let style: KeyButtonStyle

        var body: some View {
            configuration.label
                .foregroundStyle(style.text)
                .frame(maxWidth: style.width ?? .infinity, minHeight: style.height)
                .background(style.fill, in: style.shape)
                .overlay(style.shape.fill(Theme.ink.opacity(configuration.isPressed ? 0.12 : 0)))
                .contentShape(style.shape)
                .opacity(isEnabled ? 1 : 0.4)
        }
    }
}

extension ButtonStyle where Self == KeyButtonStyle<Capsule> {
    /// The full width amber button of a screen.
    static var primary: Self { KeyButtonStyle(shape: Capsule(), height: 34, fill: Theme.accent, text: Theme.onAccent) }
}
