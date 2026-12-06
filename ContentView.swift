import SwiftUI
import WebKit

struct ContentView: View {
    @State private var browserManager: BrowserManager

    private let initialRequest: URL?

    init(initialRequest: URL? = nil, privateBrowsingEnabled: Bool = false) {
        self.initialRequest = initialRequest
        _browserManager = State(
            initialValue: BrowserManager(privateBrowsingEnabled: privateBrowsingEnabled)
        )
    }

    var body: some View {
        NavigationStack {
            BrowserView()
                .overlay { contentUnavailable }
                .navigationTitle(browserManager.privateBrowsingEnabled ? "Private Browsing" : "")
        }
        .focusedSceneValue(browserManager)
        .environment(browserManager)
        .task {
            if let initialRequest {
                browserManager.navigateTo(initialRequest)
            }
        }
    }

    @ViewBuilder
    private var contentUnavailable: some View {
        if initialRequest == nil && browserManager.currentRequest == nil {
            if browserManager.privateBrowsingEnabled {
                ContentUnavailableView("Private Browsing", systemImage: "eyeglasses")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.background)
            } else {
                ContentUnavailableView("Enter a website to get started.", systemImage: "globe")
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.background)
            }
        }
    }
}

#Preview {
    ContentView()
}
