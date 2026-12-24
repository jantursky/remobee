import RemoBeeKit
import SwiftUI

/// RemoBee's own marks for the app buttons. They hint at each app without copying its logo.
struct AppMark: View {
    let app: TVApp

    var body: some View {
        ZStack {
            ForEach(Array(app.parts.enumerated()), id: \.offset) { _, part in
                if let width = part.width {
                    Outline(path: part.path).stroke(style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
                } else {
                    Outline(path: part.path).fill()
                }
            }
        }
        .frame(width: 20, height: 20)
        .foregroundStyle(app.color)
    }

    private struct Outline: Shape {
        let path: Path

        func path(in rect: CGRect) -> Path { path }
    }
}

/// A piece of a mark on a 20 pt grid, filled when it has no line width.
private struct Part {
    let path: Path
    var width: CGFloat?

    static func line(_ width: CGFloat, _ draw: (inout Path) -> Void) -> Part {
        Part(path: Path(draw), width: width)
    }

    static func triangle(_ a: CGPoint, _ b: CGPoint, _ c: CGPoint) -> [Part] {
        let path = Path {
            $0.addLines([a, b, c])
            $0.closeSubpath()
        }
        // The thin line rounds the corners of the filled shape.
        return [Part(path: path), Part(path: path, width: 1)]
    }
}

private func at(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: x, y: y) }

extension TVApp {
    /// The color each service is known by. Disney+ blue is lighter on the dark keys to stay visible.
    fileprivate var color: Color {
        switch self {
        case .netflix: Theme.dynamic(light: 0xE50914, dark: 0xE50914)
        case .youTube: Theme.dynamic(light: 0xFF0000, dark: 0xFF0000)
        case .primeVideo: Theme.dynamic(light: 0x00A8E1, dark: 0x00A8E1)
        case .disneyPlus: Theme.dynamic(light: 0x113CCF, dark: 0x4C8DFF)
        case .spotify: Theme.dynamic(light: 0x1DB954, dark: 0x1ED760)
        case .appleTV: Theme.ink
        }
    }

    fileprivate var parts: [Part] {
        switch self {
        case .netflix:
            [.line(2.6) { $0.addLines([at(6, 16), at(6, 4), at(14, 16), at(14, 4)]) }]
        case .youTube:
            [.line(1.7) { $0.addRoundedRect(in: CGRect(x: 2, y: 4.5, width: 16, height: 11), cornerSize: CGSize(width: 3.5, height: 3.5)) }]
                + Part.triangle(at(8.4, 7.4), at(13, 10), at(8.4, 12.6))
        case .primeVideo:
            Part.triangle(at(7, 3.5), at(14, 7.75), at(7, 12)) + [
                .line(1.8) {
                    $0.move(to: at(3.5, 14))
                    $0.addQuadCurve(to: at(16.5, 14), control: at(10, 19))
                }
            ]
        case .disneyPlus:
            [
                .line(1.6) {
                    $0.move(to: at(3, 9))
                    $0.addQuadCurve(to: at(17, 7), control: at(9, 1.5))
                },
                .line(2.2) {
                    $0.addLines([at(10, 9.5), at(10, 16.5)])
                    $0.addLines([at(6.5, 13), at(13.5, 13)])
                },
            ]
        case .spotify:
            [
                .line(1.6) {
                    $0.addEllipse(in: CGRect(x: 2, y: 2, width: 16, height: 16))
                    $0.move(to: at(5.8, 7.8))
                    $0.addQuadCurve(to: at(14.2, 8.4), control: at(10, 6.2))
                    $0.move(to: at(6.4, 10.8))
                    $0.addQuadCurve(to: at(13.4, 11.4), control: at(10, 9.6))
                    $0.move(to: at(7, 13.6))
                    $0.addQuadCurve(to: at(12.6, 14.2), control: at(10, 12.8))
                }
            ]
        case .appleTV:
            [
                .line(2) {
                    $0.move(to: at(5.5, 4.5))
                    $0.addLine(to: at(5.5, 13))
                    $0.addQuadCurve(to: at(8.5, 15), control: at(5.5, 15.5))
                    $0.addLines([at(3, 8), at(8.5, 8)])
                    $0.addLines([at(11, 8), at(14, 15.5), at(17, 8)])
                }
            ]
        }
    }
}
