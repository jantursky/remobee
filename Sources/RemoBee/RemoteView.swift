import RemoBeeKit
import SwiftUI

struct RootView: View {
    let model: RemoteModel

    var body: some View {
        VStack(spacing: 12) {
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
        .padding(16)
        .frame(width: 272)
        .background(Theme.canvas)
    }

    private var isCovered: Bool { model.showsSettings || model.showsKeyboard }
}

private struct Header: View {
    let model: RemoteModel

    var body: some View {
        HStack {
            Text("RemoBee")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Theme.accent)
            Spacer()
            Button {
                model.showsKeyboard.toggle()
            } label: {
                Image(systemName: model.showsKeyboard ? "xmark" : "keyboard")
            }
            .buttonStyle(.plain)
            .keyboardShortcut("t")
            .help(model.showsKeyboard ? "Close keyboard (⌘T)" : "Type on the TV (⌘T)")
            .accessibilityLabel(model.showsKeyboard ? "Close keyboard" : "Type on the TV")
            Button {
                model.showsSettings.toggle()
            } label: {
                Image(systemName: model.showsSettings ? "xmark" : "gearshape")
            }
            .buttonStyle(.plain)
            .keyboardShortcut(",")
            .help(model.showsSettings ? "Close settings (⌘,)" : "Settings (⌘,)")
            .accessibilityLabel(model.showsSettings ? "Close settings" : "Settings")
            Button {
                NSApplication.shared.terminate(nil)
            } label: {
                Image(systemName: "power.circle")
            }
            .buttonStyle(.plain)
            .keyboardShortcut("q")
            .help("Quit RemoBee (⌘Q)")
            .accessibilityLabel("Quit RemoBee")
        }
        .foregroundStyle(Theme.muted)
    }
}

struct RemoteView: View {
    let model: RemoteModel

    var body: some View {
        VStack(spacing: 12) {
            HStack(spacing: 8) {
                button("Power on", .powerOn, "p", modifiers: .command, filled: true)
                button("Power off", .powerOff, "o", modifiers: .command)
            }
            directionPad
            HStack(spacing: 8) {
                icon("arrow.uturn.backward", "Back", .key(.back), .delete)
                icon("house", "Home", .key(.home), "h")
                icon("rectangle.on.rectangle", "Source", .key(.source), "s")
            }
            HStack(spacing: 8) {
                icon("speaker.minus", "Volume down", .key(.volumeDown), "-")
                icon("speaker.slash", "Mute", .key(.mute), "m")
                icon("speaker.plus", "Volume up", .key(.volumeUp), "+")
            }
            HStack(spacing: 8) {
                button("CH −", .key(.channelDown), .pageDown)
                button("CH +", .key(.channelUp), .pageUp)
            }
            HStack(spacing: 8) {
                icon("backward", "Rewind", .key(.rewind), "[")
                icon("play", "Play", .key(.play), .space)
                icon("pause", "Pause", .key(.pause), "p")
                icon("forward", "Fast forward", .key(.fastForward), "]")
            }
            HStack(spacing: 8) {
                button("Netflix", .launch(.netflix), "n")
                button("YouTube", .launch(.youTube), "y")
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

    private var directionPad: some View {
        Grid(horizontalSpacing: 8, verticalSpacing: 8) {
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                icon("chevron.up", "Up", .key(.up), .upArrow)
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
            }
            GridRow {
                icon("chevron.left", "Left", .key(.left), .leftArrow)
                button("OK", .key(.ok), .return, filled: true, height: 48)
                icon("chevron.right", "Right", .key(.right), .rightArrow)
            }
            GridRow {
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
                icon("chevron.down", "Down", .key(.down), .downArrow)
                Color.clear.gridCellUnsizedAxes([.horizontal, .vertical])
            }
        }
        .padding(12)
        .background(Theme.subtle, in: .rect(cornerRadius: 24))
    }

    private func button(
        _ title: String,
        _ action: RemoteAction,
        _ key: KeyEquivalent,
        modifiers: EventModifiers = [],
        filled: Bool = false,
        height: CGFloat = 36
    ) -> some View {
        Button(title) { run(action) }
            .buttonStyle(PillButtonStyle(filled: filled, height: height))
            .keyboardShortcut(key, modifiers: modifiers)
            .help("\(title) (\(Shortcut.label(key, modifiers)))")
    }

    private func icon(_ symbol: String, _ title: String, _ action: RemoteAction, _ key: KeyEquivalent) -> some View {
        Button {
            run(action)
        } label: {
            Image(systemName: symbol)
        }
        .buttonStyle(PillButtonStyle(height: 40))
        .keyboardShortcut(key, modifiers: [])
        .help("\(title) (\(Shortcut.label(key, [])))")
        .accessibilityLabel(title)
    }

    private func run(_ action: RemoteAction) {
        Task { await model.perform(action) }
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

struct KeyboardView: View {
    let model: RemoteModel
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Type on the TV")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(Theme.accent)
            TextField("Text", text: $text, prompt: Text("Search, password…"))
                .textFieldStyle(.plain)
                .labelsHidden()
                .autocorrectionDisabled()
                .padding(.horizontal, 12)
                .frame(height: 32)
                .background(Theme.subtle, in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.border))
                .focused($focused)
            Button("Send") { Task { await model.perform(.text(text)) } }
                .buttonStyle(PillButtonStyle())
                .keyboardShortcut(.defaultAction)
                .disabled(text.isEmpty)
            Text("Open a text field on the TV first. Sending replaces what is in it.")
                .font(.system(size: 11))
                .foregroundStyle(Theme.muted)
                .fixedSize(horizontal: false, vertical: true)
        }
        .onAppear { focused = true }
    }
}

struct SettingsView: View {
    let model: RemoteModel
    @State private var ip = ""
    @State private var mac = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            label("TVs on your network")
            if model.found.isEmpty {
                note("Looking for TVs… Turn yours on, or type its address below.")
            }
            ForEach(model.found) { tv in
                Button {
                    Task { await model.choose(tv) }
                } label: {
                    VStack(spacing: 1) {
                        Text(tv.name).lineLimit(1)
                        Text(tv.host.description).font(.system(size: 11)).opacity(0.7)
                    }
                    .padding(.horizontal, 12)
                }
                .buttonStyle(PillButtonStyle(filled: tv.host.description == model.ip, height: 44))
            }
            field("TV IP address", text: $ip, example: "192.168.1.50")
            field("MAC address", text: $mac, example: "filled in from the TV")
            Button("Save and test") {
                guard model.save(ip: ip, mac: mac) else { return }
                Task { await model.testConnection() }
            }
            .buttonStyle(PillButtonStyle())
            .keyboardShortcut(.defaultAction)
            note("Turn on \u{201C}Power on with mobile\u{201D} on the TV so RemoBee can wake it.")
        }
        .task { await model.discover() }
        .onChange(of: model.ip) { ip = model.ip }
        .onChange(of: model.mac) { mac = model.mac }
        .onAppear {
            ip = model.ip
            mac = model.mac
        }
    }

    private func label(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(Theme.accent)
    }

    private func note(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 11))
            .foregroundStyle(Theme.muted)
            .fixedSize(horizontal: false, vertical: true)
    }

    private func field(_ title: String, text: Binding<String>, example: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            label(title)
            TextField(title, text: text, prompt: Text(example))
                .textFieldStyle(.plain)
                .labelsHidden()
                .autocorrectionDisabled()
                .padding(.horizontal, 12)
                .frame(height: 32)
                .background(Theme.subtle, in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.border))
        }
    }
}

/// Laid over the bottom of the window, so showing it never changes the window's size.
struct StatusLine: View {
    let status: Status
    let dismiss: () -> Void

    var body: some View {
        switch status {
        case .idle: EmptyView()
        case .busy(let text): card(text, Theme.muted)
        case .success(let text):
            card(text, Theme.accent)
                .task(id: text) {
                    guard (try? await Task.sleep(for: .seconds(3))) != nil else { return }
                    dismiss()
                }
        case .failure(let text): card(text, Theme.danger)
        }
    }

    private func card(_ text: String, _ color: Color) -> some View {
        Button(action: dismiss) {
            Text(text)
                .font(.system(size: 12))
                .foregroundStyle(color)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity)
                .padding(10)
                .background(Theme.subtle, in: .rect(cornerRadius: 12))
                .overlay(RoundedRectangle(cornerRadius: 12).strokeBorder(Theme.border))
        }
        .buttonStyle(.plain)
        .help("Click to hide")
    }
}
