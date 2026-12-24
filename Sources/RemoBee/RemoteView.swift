import RemoBeeKit
import SwiftUI

struct RootView: View {
    let model: RemoteModel

    var body: some View {
        VStack(spacing: 14) {
            Header(model: model)
            // The menu bar window does not follow a change of height, so the remote always sets the size.
            // While the settings cover it, it is disabled, which also turns its shortcuts off.
            RemoteView(model: model)
                .opacity(isCovered ? 0 : 1)
                .disabled(isCovered)
                .accessibilityHidden(isCovered)
                .overlay(alignment: .top) {
                    if model.showsSettings {
                        ScrollView { SettingsView(model: model) }
                            .scrollBounceBehavior(.basedOnSize)
                    } else if model.showsKeyboard {
                        KeyboardView(model: model)
                    }
                }
                .overlay(alignment: .bottom) {
                    StatusLine(status: model.status) { model.dismissStatus() }
                }
        }
        .padding(14)
        .frame(width: 272)
        .foregroundStyle(Theme.ink)
        .background(Theme.canvas)
        .onChange(of: model.appearance, initial: true) {
            NSApplication.shared.appearance = model.appearance.appKit
        }
        .task(id: model.ip) { await model.refreshName() }
    }

    private var isCovered: Bool { model.showsSettings || model.showsKeyboard }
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
            .buttonStyle(.plain)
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
                .background(isOpen ? Theme.surface : .clear, in: Circle())
        }
        .buttonStyle(.plain)
        .keyboardShortcut(key)
        .help("\(isOpen ? close : open) (\(Shortcut.label(key, .command)))")
        .accessibilityLabel(isOpen ? close : open)
    }

    private func symbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.system(size: 14))
            .frame(width: 26, height: 26)
            .contentShape(Circle())
    }
}

struct RemoteView: View {
    let model: RemoteModel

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
            HStack(spacing: 8) {
                app("Netflix", .netflix, "n")
                app("YouTube", .youTube, "y")
            }
        }
        .background { digits }
    }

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
            .buttonStyle(.primary)
            .shortcut("Power on", "p", .command)
            Button {
                run(.powerOff)
            } label: {
                Text("Power off")
                    .font(.system(size: 13, weight: .medium))
            }
            .buttonStyle(KeyButtonStyle(shape: Capsule(), height: 34))
            .shortcut("Power off", "o", .command)
        }
    }

    private var directionWheel: some View {
        ZStack {
            Circle().fill(Theme.surface)
            arrow("chevron.up", "Up", .key(.up), .upArrow, width: 104, height: 52).offset(y: -78)
            arrow("chevron.down", "Down", .key(.down), .downArrow, width: 104, height: 52).offset(y: 78)
            arrow("chevron.left", "Left", .key(.left), .leftArrow, width: 52, height: 104).offset(x: -78)
            arrow("chevron.right", "Right", .key(.right), .rightArrow, width: 52, height: 104).offset(x: 78)
            Button {
                run(.key(.ok))
            } label: {
                Text("OK").font(.system(size: 17, weight: .semibold))
            }
            .buttonStyle(KeyButtonStyle(shape: Circle(), width: 104, height: 104, fill: Theme.raised))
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

    private func arrow(
        _ symbol: String,
        _ title: String,
        _ action: RemoteAction,
        _ key: KeyEquivalent,
        width: CGFloat,
        height: CGFloat
    ) -> some View {
        Button {
            run(action)
        } label: {
            Image(systemName: symbol).font(.system(size: 17, weight: .semibold))
        }
        .buttonStyle(KeyButtonStyle(shape: Capsule(), width: width, height: height, fill: .clear))
        .frame(width: width, height: height)
        .shortcut(title, key)
    }

    private func round(_ symbol: String, _ title: String, _ action: RemoteAction, _ key: KeyEquivalent) -> some View {
        Button {
            run(action)
        } label: {
            Image(systemName: symbol).font(.system(size: 17))
        }
        .buttonStyle(KeyButtonStyle(shape: Circle(), width: 52, height: 52))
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
        .buttonStyle(KeyButtonStyle(shape: Capsule(), width: 52, height: 48, fill: .clear))
        .shortcut(title, key)
    }

    private func transport(_ symbol: String, _ title: String, _ action: RemoteAction, _ key: KeyEquivalent) -> some View {
        Button {
            run(action)
        } label: {
            Image(systemName: symbol).font(.system(size: 14))
        }
        .buttonStyle(KeyButtonStyle(shape: Capsule(), height: 36, fill: .clear))
        .shortcut(title, key)
    }

    private func app(_ title: String, _ app: TVApp, _ key: KeyEquivalent) -> some View {
        Button {
            run(.launch(app))
        } label: {
            Text(title).font(.system(size: 13, weight: .medium))
        }
        .buttonStyle(KeyButtonStyle(shape: RoundedRectangle(cornerRadius: 8), height: 34))
        .shortcut(title, key)
    }

    private func run(_ action: RemoteAction) {
        Task { await model.perform(action) }
    }
}

extension View {
    /// Keyboard shortcut of a remote key, shown in its tooltip and read out by VoiceOver.
    fileprivate func shortcut(_ title: String, _ key: KeyEquivalent, _ modifiers: EventModifiers = []) -> some View {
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
