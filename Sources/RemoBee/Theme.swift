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

    static func dynamic(light: UInt32, dark: UInt32) -> Color {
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
    /// Shows the key as pressed, for presses that did not come from the pointer.
    var lit = false
    /// Off for keys that are part of a bigger shape and would come loose from it.
    var shrinks = true
    /// How visible a disabled key stays.
    var disabledOpacity = 0.4

    func makeBody(configuration: Configuration) -> some View {
        Key(configuration: configuration, style: self)
    }

    private struct Key: View {
        @Environment(\.isEnabled) private var isEnabled
        @Environment(\.accessibilityReduceMotion) private var reduceMotion
        @State private var hovering = false
        let configuration: ButtonStyleConfiguration
        let style: KeyButtonStyle

        private var isDown: Bool { configuration.isPressed || style.lit }

        var body: some View {
            configuration.label
                .foregroundStyle(style.text)
                .frame(maxWidth: style.width ?? .infinity, minHeight: style.height)
                .background(style.fill, in: style.shape)
                .overlay(style.shape.fill(Theme.ink.opacity(isDown ? 0.18 : hovering && isEnabled ? 0.1 : 0)))
                .scaleEffect(isDown && style.shrinks && !reduceMotion ? 0.93 : 1)
                // Down at once, back slowly, so even a quick click is seen.
                .animation(isDown ? nil : .easeOut(duration: 0.25), value: isDown)
                .animation(.easeInOut(duration: 0.2), value: hovering)
                // Not `onHover`: that takes the whole frame, and the arrows of the wheel share one.
                .onContinuousHover { phase in
                    guard case .active(let point) = phase, let width = style.width else {
                        if case .active = phase { hovering = true } else { hovering = false }
                        return
                    }
                    let frame = CGRect(x: 0, y: 0, width: width, height: style.height)
                    hovering = style.shape.path(in: frame).contains(point)
                }
                .contentShape(style.shape)
                .opacity(isEnabled ? 1 : style.disabledOpacity)
        }
    }
}

/// A quarter of the ring around the OK key.
struct RingSector: Shape {
    /// Where the middle of the quarter points, clockwise from the right.
    let direction: Angle
    let hole: CGFloat

    func path(in rect: CGRect) -> Path {
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let start = direction - .degrees(45)
        let end = direction + .degrees(45)
        var path = Path()
        path.addArc(center: center, radius: min(rect.width, rect.height) / 2, startAngle: start, endAngle: end, clockwise: false)
        path.addArc(center: center, radius: hole, startAngle: end, endAngle: start, clockwise: true)
        path.closeSubpath()
        return path
    }
}

extension ButtonStyle where Self == KeyButtonStyle<Capsule> {
    /// The full width amber button of a screen.
    static var primary: Self { KeyButtonStyle(shape: Capsule(), height: 34, fill: Theme.accent, text: Theme.onAccent) }
}
