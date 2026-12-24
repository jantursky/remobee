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

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            televisions
            field("TV IP address", text: $ip, example: "192.168.1.50")
            field("MAC address", text: $mac, example: "filled in from the TV")
            Button {
                guard model.save(ip: ip, mac: mac) else { return }
                Task { await model.testConnection() }
            } label: {
                Text("Save and test").font(.system(size: 13, weight: .semibold))
            }
            .buttonStyle(.primary)
            .keyboardShortcut(.defaultAction)
            Note("Turn on \u{201C}Power on with mobile\u{201D} on the TV so RemoBee can wake it.")
            appButtons
            VStack(alignment: .leading, spacing: 6) {
                heading("Appearance")
                Picker("Appearance", selection: $model.appearance) {
                    ForEach(Appearance.allCases, id: \.self) { Text($0.rawValue.capitalized) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
            }
        }
        .task { await model.discover() }
        .onChange(of: model.ip) { ip = model.ip }
        .onChange(of: model.mac) { mac = model.mac }
        .onAppear {
            ip = model.ip
            mac = model.mac
        }
    }

    private var appButtons: some View {
        VStack(alignment: .leading, spacing: 6) {
            heading("App buttons")
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 2), spacing: 6) {
                ForEach(TVApp.allCases, id: \.self) { chip($0) }
            }
            Text("Up to \(RemoteModel.appSlots), shown in the order you pick them.")
                .font(.system(size: 11))
                .foregroundStyle(Theme.muted)
        }
    }

    private func chip(_ app: TVApp) -> some View {
        let place = model.apps.firstIndex(of: app)
        return Button {
            model.toggle(app)
        } label: {
            HStack(spacing: 6) {
                Text(app.rawValue).font(.system(size: 12, weight: .medium)).lineLimit(1)
                Spacer(minLength: 0)
                if let place {
                    Text("\(place + 1)").font(.system(size: 11, weight: .bold)).foregroundStyle(Theme.mark)
                }
            }
            .padding(.horizontal, 10)
        }
        .buttonStyle(KeyButtonStyle(shape: RoundedRectangle(cornerRadius: 8), height: 30, shrinks: false))
        .disabled(place == nil && model.apps.count >= RemoteModel.appSlots)
        .accessibilityAddTraits(place == nil ? [] : .isSelected)
    }

    @ViewBuilder private var televisions: some View {
        if !model.found.isEmpty {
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
        } else if model.ip.isEmpty {
            // First start: there is nothing else to show yet, so the search gets the room.
            VStack(spacing: 14) {
                Image(systemName: "tv")
                    .font(.system(size: 28))
                    .foregroundStyle(Theme.mark)
                    .frame(width: 76, height: 76)
                    .background(Theme.surface, in: Circle())
                    .padding(18)
                    .overlay(Circle().strokeBorder(Theme.line))
                    .accessibilityHidden(true)
                searching.font(.system(size: 13)).foregroundStyle(Theme.ink)
            }
            .frame(maxWidth: .infinity)
        } else {
            searching.font(.system(size: 11)).foregroundStyle(Theme.muted)
        }
    }

    private var searching: some View {
        Text("Looking for TVs… Turn yours on, or type its address below.")
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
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
