import SwiftUI

@main
struct RemoBeeApp: App {
    @State private var model = RemoteModel()

    var body: some Scene {
        MenuBarExtra("RemoBee", systemImage: "av.remote") {
            RootView(model: model)
        }
        .menuBarExtraStyle(.window)
    }
}
