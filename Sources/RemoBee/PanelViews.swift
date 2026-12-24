import RemoBeeKit
import SwiftUI

struct KeyboardView: View {
    let model: RemoteModel
    @State private var text = ""
    @FocusState private var focused: Bool

    var body: some View {
        VStack(spacing: 14) {
            TextField("Text", text: $text, prompt: Text("Search, password…").foregroundStyle(Theme.muted))
                .textFieldStyle(.plain)
                .labelsHidden()
                .autocorrectionDisabled()
                .font(.system(size: 17))
                .padding(.horizontal, 16)
                .frame(height: 48)
                .background(Theme.surface, in: .rect(cornerRadius: 20))
                .overlay(RoundedRectangle(cornerRadius: 20).strokeBorder(Theme.mark, lineWidth: 1.5))
                .focused($focused)
            Button {
                Task { await model.perform(.text(text)) }
            } label: {
                Text("Send").font(.system(size: 13, weight: .semibold))
            }
            .buttonStyle(.primary)
            .keyboardShortcut(.defaultAction)
            .disabled(text.isEmpty)
            Note("Open a text field on the TV first. Sending replaces what is in it.")
        }
        .onAppear { focused = true }
    }
}

struct SettingsView: View {
    @Bindable var model: RemoteModel
    @State private var ip = ""
    @State private var mac = ""
    @State private var opened: Section?

    /// What the TV card has unfolded under it. One at a time keeps the window short.
    private enum Section {
        case televisions, address
    }

    var body: some View {
        if model.picksApps { AppPicker(model: model) } else { overview }
    }

    private var overview: some View {
        VStack(alignment: .leading, spacing: 14) {
            if model.ip.isEmpty {
                // First start: there is nothing to sum up yet, so the search gets the room.
                if model.found.isEmpty { searchingPicture } else { televisions }
                address
            } else {
                card
                switch opened {
                case .televisions: televisions
                case .address: address
                case nil: EmptyView()
                }
            }
            appButtons
            appearance
        }
        .task { await model.discover() }
        .task(id: model.ip) { await model.checkTV() }
        .onChange(of: model.ip) {
            ip = model.ip
            opened = nil
        }
        .onChange(of: model.mac) { mac = model.mac }
        .onAppear {
            ip = model.ip
            mac = model.mac
        }
    }

    private var card: some View {
        VStack(spacing: 8) {
            Image(systemName: "tv")
                .font(.system(size: 24))
                .foregroundStyle(Theme.mark)
                .frame(width: 56, height: 56)
                .background(Theme.raised, in: Circle())
                .accessibilityHidden(true)
            VStack(spacing: 2) {
                Text(model.name.isEmpty ? "Samsung TV" : model.name)
                    .font(.system(size: 15, weight: .semibold))
                    .lineLimit(1)
                HStack(spacing: 6) {
                    Circle().fill(model.online ? Theme.success : Theme.muted).frame(width: 7, height: 7)
                    Text(model.mac.isEmpty ? model.ip : "\(model.ip) · \(model.mac)")
                        .font(.system(size: 11))
                        .foregroundStyle(Theme.muted)
                        .lineLimit(1)
                }
                .accessibilityElement(children: .combine)
                .accessibilityValue(model.online ? "Online" : "Not answering")
                .help(model.online ? "The TV answers" : "The TV does not answer")
            }
            HStack(spacing: 6) {
                unfold("Other TV", .televisions)
                unfold("Edit address", .address)
            }
        }
        .padding(EdgeInsets(top: 16, leading: 14, bottom: 12, trailing: 14))
        .frame(maxWidth: .infinity)
        .background(Theme.surface, in: .rect(cornerRadius: 20))
    }

    private func unfold(_ title: String, _ section: Section) -> some View {
        Button {
            opened = opened == section ? nil : section
        } label: {
            Text(title).font(.system(size: 12, weight: .medium))
        }
        .buttonStyle(KeyButtonStyle(shape: Capsule(), height: 28, fill: Theme.raised, lit: opened == section))
    }

    private var address: some View {
        VStack(alignment: .leading, spacing: 14) {
            field("TV IP address", text: $ip, example: "192.168.1.50")
            field("MAC address", text: $mac, example: "filled in from the TV")
            Button {
                guard model.save(ip: ip, mac: mac) else { return }
                // Saving closes the settings, so the answer shows on the remote.
                Task { await model.testConnection() }
            } label: {
                Text("Save and test").font(.system(size: 13, weight: .semibold))
            }
            .buttonStyle(.primary)
            .keyboardShortcut(.defaultAction)
            Note("Turn on \u{201C}Power on with mobile\u{201D} on the TV so RemoBee can wake it.")
        }
    }

    @ViewBuilder private var televisions: some View {
        if model.found.isEmpty {
            Note("Looking for TVs… Turn yours on, or type its address.")
        } else {
            VStack(alignment: .leading, spacing: 6) {
                heading("TVs on your network")
                VStack(spacing: 0) {
                    ForEach(model.found) { tv in
                        if tv != model.found.first { Theme.line.frame(height: 1) }
                        row(tv)
                    }
                }
                .background(Theme.surface)
                .clipShape(.rect(cornerRadius: 16))
            }
        }
    }

    private var searchingPicture: some View {
        VStack(spacing: 14) {
            Image(systemName: "tv")
                .font(.system(size: 28))
                .foregroundStyle(Theme.mark)
                .frame(width: 76, height: 76)
                .background(Theme.surface, in: Circle())
                .padding(18)
                .overlay(Circle().strokeBorder(Theme.line))
                .accessibilityHidden(true)
            Text("Looking for TVs… Turn yours on, or type its address below.")
                .font(.system(size: 13))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity)
    }

    private func row(_ tv: DiscoveredTV) -> some View {
        let chosen = tv.host.description == model.ip
        return Button {
            Task { await model.choose(tv) }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 0) {
                    Text(tv.name).font(.system(size: 13, weight: .medium)).lineLimit(1)
                    Text(tv.host.description).font(.system(size: 11)).foregroundStyle(Theme.muted)
                }
                Spacer()
                if chosen {
                    Image(systemName: "checkmark")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(Theme.mark)
                }
            }
            .padding(.horizontal, 14)
        }
        .buttonStyle(KeyButtonStyle(shape: Rectangle(), height: 48))
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }

    /// The row as it looks on the remote. The choosing happens in its own screen.
    private var appButtons: some View {
        VStack(alignment: .leading, spacing: 8) {
            heading("Your buttons")
            AppSlots(model: model)
            Button {
                model.picksApps = true
            } label: {
                Label("Choose apps", systemImage: "square.grid.2x2")
                    .font(.system(size: 12, weight: .medium))
            }
            .buttonStyle(KeyButtonStyle(shape: Capsule(), height: 30))
        }
    }

    private var appearance: some View {
        HStack {
            ForEach(Appearance.allCases, id: \.self) { choice in
                if choice != Appearance.allCases.first { Spacer() }
                swatch(choice)
            }
        }
        .padding(.horizontal, 8)
    }

    private func swatch(_ choice: Appearance) -> some View {
        let chosen = model.appearance == choice
        return Button {
            model.appearance = choice
        } label: {
            VStack(spacing: 6) {
                HStack(spacing: 0) {
                    if choice != .dark { Color(white: 0.93) }
                    if choice != .light { Color(white: choice == .system ? 0.29 : 0) }
                }
                .frame(width: 36, height: 36)
                .clipShape(Circle())
                .overlay(Circle().strokeBorder(Theme.line))
                .padding(3)
                .overlay(Circle().strokeBorder(chosen ? Theme.mark : .clear, lineWidth: 2))
                Text(choice.rawValue.capitalized)
                    .font(.system(size: 11))
                    .foregroundStyle(chosen ? Theme.ink : Theme.muted)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(choice.rawValue.capitalized) appearance")
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }

    private func heading(_ title: String) -> some View {
        Text(title)
            .font(.system(size: 11, weight: .semibold))
            .foregroundStyle(Theme.muted)
    }

    private func field(_ title: String, text: Binding<String>, example: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            heading(title)
            TextField(title, text: text, prompt: Text(example).foregroundStyle(Theme.muted))
                .textFieldStyle(.plain)
                .labelsHidden()
                .autocorrectionDisabled()
                .font(.system(size: 13))
                .padding(.horizontal, 14)
                .frame(height: 34)
                .background(Theme.surface, in: .rect(cornerRadius: 10))
        }
    }
}

private struct Note: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.system(size: 11))
            .foregroundStyle(Theme.muted)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity)
    }
}

/// Laid over the bottom of the window, so showing it never changes the window's size.
struct StatusLine: View {
    let status: Status
    let dismiss: () -> Void

    var body: some View {
        switch status {
        case .idle: EmptyView()
        case .busy(let text): card(text, dot: Theme.mark)
        case .success(let text):
            card(text, dot: Theme.success)
                .task(id: text) {
                    guard (try? await Task.sleep(for: .seconds(3))) != nil else { return }
                    dismiss()
                }
        case .failure(let text): card(text, dot: Theme.danger, fill: Theme.dangerSurface, ink: Theme.dangerInk)
        }
    }

    private func card(_ text: String, dot: Color, fill: Color = Theme.surface, ink: Color = Theme.ink) -> some View {
        Button(action: dismiss) {
            HStack(alignment: .firstTextBaseline, spacing: 10) {
                Circle().fill(dot).frame(width: 8, height: 8)
                Text(text)
                    .font(.system(size: 12))
                    .foregroundStyle(ink)
                    .multilineTextAlignment(.leading)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(fill, in: .rect(cornerRadius: 14))
            .shadow(color: .black.opacity(0.25), radius: 10, y: 4)
        }
        .buttonStyle(.plain)
        .help("Click to hide")
    }
}
