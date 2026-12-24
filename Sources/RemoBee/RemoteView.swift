import RemoBeeKit
import SwiftUI

struct RootView: View {
    let model: RemoteModel
    @State private var height: CGFloat = 0

    var body: some View {
        VStack(spacing: 14) {
            Header(model: model)
            Group {
                if model.showsSettings {
                    SettingsView(model: model)
                } else {
                    // The keyboard covers the remote and keeps its size. The covered remote is disabled,
                    // which also turns its shortcuts off.
                    RemoteView(model: model)
                        .opacity(model.showsKeyboard ? 0 : 1)
                        .disabled(model.showsKeyboard)
                        .accessibilityHidden(model.showsKeyboard)
                        .overlay(alignment: .top) {
                            if model.showsKeyboard { KeyboardView(model: model) }
                        }
                }
            }
            .overlay(alignment: .bottom) {
                StatusLine(status: model.status) { model.dismissStatus() }
            }
        }
        .padding(14)
        .frame(width: 272)
        .foregroundStyle(Theme.ink)
        .fixedSize(horizontal: false, vertical: true)
        .onGeometryChange(for: CGFloat.self) {
            $0.size.height
        } action: {
            height = $0
        }
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Theme.canvas)
        .background(WindowHeight(height: height))
        .onChange(of: model.appearance, initial: true) {
            NSApplication.shared.appearance = model.appearance.appKit
        }
        .task(id: model.ip) { await model.refreshName() }
    }
}

private struct Header: View {
    let model: RemoteModel

    var body: some View {
        HStack(spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(.system(size: 13, weight: .semibold))
                if !model.name.isEmpty, !model.showsSettings {
                    Text(model.name)
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
            }
            Spacer(minLength: 0)
            toggle(
                isOpen: model.showsKeyboard, symbol: "keyboard", key: "t",
                open: "Type on the TV", close: "Close keyboard"
            ) { model.showsKeyboard.toggle() }
            toggle(
                isOpen: model.showsSettings, symbol: "slider.horizontal.3", key: ",",
                open: "Settings", close: "Close settings"
            ) { model.showsSettings.toggle() }
            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                symbol("rectangle.portrait.and.arrow.right")
            }
            .buttonStyle(headerStyle())
            .keyboardShortcut("q")
            .help("Quit RemoBee (⌘Q)")
            .accessibilityLabel("Quit RemoBee")
        }
        .frame(height: 30)
    }

    private var title: String {
        if model.showsSettings { return model.ip.isEmpty ? "RemoBee" : "Settings" }
        return model.showsKeyboard ? "Type on the TV" : "RemoBee"
    }

    private func toggle(
        isOpen: Bool,
        symbol name: String,
        key: KeyEquivalent,
        open: String,
        close: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            symbol(isOpen ? "xmark" : name)
        }
        .buttonStyle(headerStyle(fill: isOpen ? Theme.surface : .clear))
        .keyboardShortcut(key)
        .help("\(isOpen ? close : open) (\(Shortcut.label(key, .command)))")
        .accessibilityLabel(isOpen ? close : open)
    }

    private func symbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 14))
            .frame(width: 26, height: 26)
    }

    private func headerStyle(fill: Color = .clear) -> KeyButtonStyle<Circle> {
        KeyButtonStyle(shape: Circle(), width: 26, height: 26, fill: fill)
    }
}

struct RemoteView: View {
    let model: RemoteModel
    @State private var flash: Flash?

    /// The key to light up. The number tells two presses of the same key apart.
    private struct Flash: Equatable {
        let action: RemoteAction
        let number: Int
    }

    var body: some View {
        VStack(spacing: 14) {
            power
            directionWheel
            HStack {
                round("arrow.uturn.backward", "Back", .key(.back), .delete)
                Spacer()
                round("house", "Home", .key(.home), "h")
                Spacer()
                round("rectangle.on.rectangle", "Source", .key(.source), "s")
            }
            .padding(.horizontal, 18)
            HStack {
                rocker("VOL") {
                    half("plus", "Volume up", .key(.volumeUp), "+")
                } bottom: {
                    half("minus", "Volume down", .key(.volumeDown), "-")
                }
                Spacer()
                round("speaker.slash", "Mute", .key(.mute), "m")
                Spacer()
                rocker("CH") {
                    half("chevron.up", "Channel up", .key(.channelUp), .pageUp)
                } bottom: {
                    half("chevron.down", "Channel down", .key(.channelDown), .pageDown)
                }
            }
            .padding(.horizontal, 18)
            playback
            // The row keeps its height with no app chosen, so the window keeps its size.
            HStack(spacing: 6) {
                ForEach(model.apps, id: \.self) { app($0) }
            }
            .frame(height: 34)
        }
        .background { digits }
        .task(id: flash) {
            guard (try? await Task.sleep(for: .milliseconds(120))) != nil else { return }
            flash = nil
        }
    }

    private func isLit(_ action: RemoteAction) -> Bool { flash?.action == action }

    /// The number keys have no buttons, only the keyboard presses them.
    private var digits: some View {
        let keys: [TVKey] = [.digit0, .digit1, .digit2, .digit3, .digit4, .digit5, .digit6, .digit7, .digit8, .digit9]
        return ZStack {
            ForEach(Array(keys.enumerated()), id: \.offset) { number, key in
                Button("\(number)") { run(.key(key)) }
                    .keyboardShortcut(KeyEquivalent(Character("\(number)")), modifiers: [])
            }
        }
        .opacity(0)
        .accessibilityHidden(true)
    }

    private var power: some View {
        HStack(spacing: 8) {
            Button {
                run(.powerOn)
            } label: {
                Label("Power on", systemImage: "power")
                    .font(.system(size: 13, weight: .semibold))
            }
            .buttonStyle(KeyButtonStyle(shape: Capsule(), height: 34, fill: Theme.accent, text: Theme.onAccent, lit: isLit(.powerOn)))
            .shortcut("Power on", "p", .command)
            Button {
                run(.powerOff)
            } label: {
                Text("Power off")
                    .font(.system(size: 13, weight: .medium))
            }
            .buttonStyle(KeyButtonStyle(shape: Capsule(), height: 34, lit: isLit(.powerOff)))
            .shortcut("Power off", "o", .command)
        }
    }

    private var directionWheel: some View {
        ZStack {
            Circle().fill(Theme.surface)
            arrow("chevron.up", "Up", .key(.up), .upArrow, at: .degrees(270))
            arrow("chevron.down", "Down", .key(.down), .downArrow, at: .degrees(90))
            arrow("chevron.left", "Left", .key(.left), .leftArrow, at: .degrees(180))
            arrow("chevron.right", "Right", .key(.right), .rightArrow, at: .degrees(0))
            Button {
                run(.key(.ok))
            } label: {
                Text("OK").font(.system(size: 17, weight: .semibold))
            }
            .buttonStyle(KeyButtonStyle(shape: Circle(), width: 104, height: 104, fill: Theme.raised, lit: isLit(.key(.ok))))
            .frame(width: 104, height: 104)
            .shortcut("OK", .return)
        }
        .frame(width: 208, height: 208)
        .padding(.vertical, 4)
    }

    private var playback: some View {
        HStack(spacing: 0) {
            transport("backward.fill", "Rewind", .key(.rewind), "[")
            transport("play.fill", "Play", .key(.play), .space)
            transport("pause.fill", "Pause", .key(.pause), "p")
            transport("forward.fill", "Fast forward", .key(.fastForward), "]")
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 2)
        .overlay(alignment: .top) { Theme.line.frame(height: 1) }
        .overlay(alignment: .bottom) { Theme.line.frame(height: 1) }
    }

    /// Each arrow is as big as the wheel and cut to its quarter, so it lights up and takes clicks in that shape.
    private func arrow(
        _ symbol: String,
        _ title: String,
        _ action: RemoteAction,
        _ key: KeyEquivalent,
        at direction: Angle
    ) -> some View {
        Button {
            run(action)
        } label: {
            // The tooltip sits on the symbol, because a tooltip on the button would cover the whole wheel.
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .frame(width: 44, height: 44)
                .help("\(title) (\(Shortcut.label(key, [])))")
                .offset(x: cos(direction.radians) * 78, y: sin(direction.radians) * 78)
        }
        .buttonStyle(
            KeyButtonStyle(
                shape: RingSector(direction: direction, hole: 52), width: 208, height: 208, fill: .clear,
                lit: isLit(action), shrinks: false)
        )
        .buttonRepeatBehavior(.enabled)
        .keyboardShortcut(key, modifiers: [])
        .accessibilityLabel(title)
    }

    private func round(_ symbol: String, _ title: String, _ action: RemoteAction, _ key: KeyEquivalent) -> some View {
        Button {
            run(action)
        } label: {
            Image(systemName: symbol).font(.system(size: 17))
        }
        .buttonStyle(KeyButtonStyle(shape: Circle(), width: 52, height: 52, lit: isLit(action)))
        .frame(width: 52)
        .shortcut(title, key)
    }

    private func rocker(_ title: String, @ViewBuilder top: () -> some View, @ViewBuilder bottom: () -> some View) -> some View {
        VStack(spacing: 0) {
            top()
            Text(title)
                .font(.system(size: 11, weight: .semibold))
                .foregroundStyle(Theme.muted)
                .frame(height: 24)
            bottom()
        }
        .frame(width: 52)
        .background(Theme.surface, in: Capsule())
    }

    private func half(_ symbol: String, _ title: String, _ action: RemoteAction, _ key: KeyEquivalent) -> some View {
        Button {
            run(action)
        } label: {
            Image(systemName: symbol).font(.system(size: 16, weight: .semibold))
        }
        .buttonStyle(KeyButtonStyle(shape: Capsule(), width: 52, height: 48, fill: .clear, lit: isLit(action)))
        .buttonRepeatBehavior(.enabled)
        .shortcut(title, key)
    }

    private func transport(_ symbol: String, _ title: String, _ action: RemoteAction, _ key: KeyEquivalent) -> some View {
        Button {
            run(action)
        } label: {
            Image(systemName: symbol).font(.system(size: 14))
        }
        .buttonStyle(KeyButtonStyle(shape: Capsule(), height: 36, fill: .clear, lit: isLit(action)))
        .shortcut(title, key)
    }

    private func app(_ app: TVApp) -> some View {
        Button {
            run(.launch(app))
        } label: {
            AppMark(app: app)
        }
        .buttonStyle(KeyButtonStyle(shape: RoundedRectangle(cornerRadius: 8), height: 34, lit: isLit(.launch(app))))
        .shortcut(app.rawValue, app.shortcut)
    }

    private func run(_ action: RemoteAction) {
        flash = Flash(action: action, number: (flash?.number ?? 0) + 1)
        // Felt on a Force Touch trackpad, ignored by other hardware.
        NSHapticFeedbackManager.defaultPerformer.perform(.generic, performanceTime: .now)
        Task { await model.perform(action) }
    }
}

extension View {
    /// Keyboard shortcut of a remote key, shown in its tooltip and read out by VoiceOver.
    @ViewBuilder fileprivate func shortcut(_ title: String, _ key: KeyEquivalent?, _ modifiers: EventModifiers = []) -> some View {
        if let key {
            shortcut(title, key: key, modifiers)
        } else {
            help(title).accessibilityLabel(title)
        }
    }

    private func shortcut(_ title: String, key: KeyEquivalent, _ modifiers: EventModifiers) -> some View {
        keyboardShortcut(key, modifiers: modifiers)
            .help("\(title) (\(Shortcut.label(key, modifiers)))")
            .accessibilityLabel(title)
    }
}

enum Shortcut {
    static func label(_ key: KeyEquivalent, _ modifiers: EventModifiers) -> String {
        let name =
            switch key {
            case .upArrow: "↑"
            case .downArrow: "↓"
            case .leftArrow: "←"
            case .rightArrow: "→"
            case .pageUp: "Page Up"
            case .pageDown: "Page Down"
            case .return: "Return"
            case .space: "Space"
            case .delete: "Delete"
            default: String(key.character).uppercased()
            }
        return modifiers.contains(.command) ? "⌘\(name)" : name
    }
}

extension TVApp {
    /// Only the first six have a key, the rest would have to share letters with the remote.
    var shortcut: KeyEquivalent? {
        switch self {
        case .netflix: "n"
        case .youTube: "y"
        case .primeVideo: "a"
        case .disneyPlus: "d"
        case .spotify: "f"
        case .appleTV: "v"
        default: nil
        }
    }
}
