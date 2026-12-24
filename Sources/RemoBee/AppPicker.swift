import RemoBeeKit
import SwiftUI

/// The five places for app buttons. Click removes, dragging reorders.
struct AppSlots: View {
    let model: RemoteModel

    var body: some View {
        HStack(spacing: 6) {
            ForEach(0..<RemoteModel.appSlots, id: \.self) { place in
                if place < model.apps.count {
                    filled(model.apps[place], at: place)
                } else {
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(Theme.line, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
                        .frame(height: 34)
                        .accessibilityLabel("Empty button")
                }
            }
        }
    }

    private func filled(_ app: TVApp, at place: Int) -> some View {
        Button {
            model.toggle(app)
        } label: {
            AppMark(app: app)
        }
        .buttonStyle(KeyButtonStyle(shape: RoundedRectangle(cornerRadius: 8), height: 34))
        .help("\(app.rawValue): click to remove, drag to move")
        .accessibilityLabel("Remove \(app.rawValue)")
        .contextMenu {
            Button("Move left") { model.move(app, to: place - 1) }.disabled(place == 0)
            Button("Move right") { model.move(app, to: place + 1) }.disabled(place == model.apps.count - 1)
            Button("Remove") { model.toggle(app) }
        }
        .draggable(app.rawValue)
        .dropDestination(for: String.self) { names, _ in
            guard let moved = names.first.flatMap(TVApp.init) else { return false }
            model.move(moved, to: place)
            return true
        }
    }
}

/// Searchable list of every app RemoBee can start.
struct AppPicker: View {
    let model: RemoteModel
    @State private var search = ""
    @State private var filter = Filter.all
    @FocusState private var searching: Bool

    private enum Filter: Hashable {
        case all, onTV
        case category(AppCategory)

        var title: String {
            switch self {
            case .all: "All"
            case .onTV: "On my TV"
            case .category(let category): category.rawValue
            }
        }
    }

    private var filters: [Filter] {
        [.all] + AppCategory.allCases.map(Filter.category)
    }

    private var shown: [TVApp] {
        TVApp.allCases.filter { app in
            let matches =
                switch filter {
                case .all: true
                case .onTV: model.installed.contains(app)
                case .category(let category): app.category == category
                }
            return matches && (search.isEmpty || app.rawValue.localizedCaseInsensitiveContains(search))
        }
        .sorted { $0.rawValue.localizedCaseInsensitiveCompare($1.rawValue) == .orderedAscending }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Button {
                    model.picksApps = false
                } label: {
                    Label("Done", systemImage: "chevron.left")
                        .font(.system(size: 12, weight: .medium))
                        .padding(.horizontal, 10)
                }
                .buttonStyle(KeyButtonStyle(shape: Capsule(), width: 72, height: 26))
                .keyboardShortcut(.cancelAction)
                Spacer()
                Text(
                    model.apps.count < RemoteModel.appSlots
                        ? "\(model.apps.count) of \(RemoteModel.appSlots)" : "Full. Click a button to free it."
                )
                .font(.system(size: 11))
                .foregroundStyle(Theme.muted)
            }
            AppSlots(model: model)
            HStack(spacing: 6) {
                searchField
                if !model.installed.isEmpty {
                    chip(.onTV, height: 32).frame(width: 80)
                }
            }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 4), spacing: 6) {
                ForEach(filters, id: \.self) { chip($0) }
            }
            ScrollView {
                if shown.isEmpty {
                    Text("No app matches.")
                        .font(.system(size: 12))
                        .foregroundStyle(Theme.muted)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 24)
                } else {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 6), count: 3), spacing: 6) {
                        ForEach(shown, id: \.self) { tile($0) }
                    }
                }
            }
            .frame(height: 300)
        }
        .task(id: model.ip) { await model.findInstalledApps() }
        .onAppear { searching = true }
    }

    private var searchField: some View {
        HStack(spacing: 8) {
            Image(systemName: "magnifyingglass").font(.system(size: 12)).foregroundStyle(Theme.muted)
            TextField("Search apps", text: $search, prompt: Text("Search apps").foregroundStyle(Theme.muted))
                .textFieldStyle(.plain)
                .labelsHidden()
                .autocorrectionDisabled()
                .font(.system(size: 13))
                .focused($searching)
        }
        .padding(.horizontal, 12)
        .frame(height: 32)
        .background(Theme.surface, in: .rect(cornerRadius: 10))
    }

    private func chip(_ choice: Filter, height: CGFloat = 24) -> some View {
        let chosen = filter == choice
        return Button {
            filter = choice
        } label: {
            Text(choice.title)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(chosen ? Theme.onAccent : Theme.ink)
                .frame(maxWidth: .infinity)
                .frame(height: height)
                .background(chosen ? Theme.accent : Theme.surface, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(chosen ? .isSelected : [])
    }

    private func tile(_ app: TVApp) -> some View {
        let place = model.apps.firstIndex(of: app)
        let onTV = model.installed.contains(app)
        return Button {
            model.toggle(app)
        } label: {
            VStack(spacing: 4) {
                AppMark(app: app)
                Text(app.rawValue).font(.system(size: 10)).lineLimit(1).padding(.horizontal, 4)
            }
        }
        .buttonStyle(
            KeyButtonStyle(shape: RoundedRectangle(cornerRadius: 10), height: 56, disabledOpacity: 0.65)
        )
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(place == nil ? .clear : Theme.mark, lineWidth: 1.5))
        .overlay(alignment: .topTrailing) {
            if let place {
                Text("\(place + 1)").font(.system(size: 10, weight: .bold)).foregroundStyle(Theme.mark).padding(5)
            }
        }
        .overlay(alignment: .topLeading) {
            if onTV { Circle().fill(Theme.success).frame(width: 5, height: 5).padding(7) }
        }
        .disabled(place == nil && model.apps.count >= RemoteModel.appSlots)
        .help(onTV ? "\(app.rawValue), installed on the TV" : app.rawValue)
        .accessibilityLabel(app.rawValue)
        .accessibilityValue(onTV ? "Installed on the TV" : "")
        .accessibilityAddTraits(place == nil ? [] : .isSelected)
    }
}
