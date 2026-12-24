import SwiftUI

@main
struct RemoBeeApp: App {
    @State private var model = RemoteModel()

    var body: some Scene {
        MenuBarExtra {
            RootView(model: model)
        } label: {
            Image(nsImage: MenuBarIcon.image)
        }
        .menuBarExtraStyle(.window)
    }
}
