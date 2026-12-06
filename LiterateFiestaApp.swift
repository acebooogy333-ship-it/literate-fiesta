import SwiftUI

@main
struct LiterateFiestaApp: App {
    @FocusedValue(BrowserManager.self) private var manager

    var body: some Scene {
        WindowGroup(id: "New Window", for: URL.self) { $url in
            ContentView(initialRequest: url)
                .environment(\.openURL, OpenURLAction { url in
                    guard let manager else {
                        return .systemAction(url)
                    }
                    manager.openURL(url)
                    manager.urlToOpen = nil
                    return .handled
                })
        }
        .windowResizability(.contentSize)

        WindowGroup(id: "Private Window", for: URL?.self) { $url in
            ContentView(initialRequest: url.flatMap { $0 }, privateBrowsingEnabled: true)
                .environment(\.openURL, OpenURLAction { url in
                    guard let manager else {
                        return .systemAction(url)
                    }
                    manager.openURL(url)
                    manager.urlToOpen = nil
                    return .handled
                })
        }
        .windowResizability(.contentSize)
    }
}
