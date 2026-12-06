/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
A web view with toolbar controls.
*/

import SwiftUI
import WebKit

/// Displays a webpage with toolbar controls.
struct BrowserView: View {
    @Environment(BrowserManager.self) private var browserManager
    @Environment(\.openURL) private var openURL
    @State private var error: Error?
    @State private var isPresented = false

    var body: some View {
        @Bindable var browserManager = browserManager

        // Displays the current webpage in a `WebView`.
        WebView(browserManager.page)
            .scrollBounceBehavior(.basedOnSize, axes: [.vertical, .horizontal])
            .ignoresSafeArea(.all, edges: .bottom)
            .navigationSplitViewColumnWidth(min: 800, ideal: 800)

            // Adds website and navigation controls to the browser.
            .browserToolbar()

            // Shows link previews when someone presses a link.
            .webViewLinkPreviews(.enabled)

            // Enables swipe gestures for navigation.
            .webViewBackForwardNavigationGestures(.enabled)

            // Makes web text content selectable.
            .webViewTextSelection(.enabled)

            // Enables system magnification gestures.
            .webViewMagnificationGestures(.enabled)

            // Makes web content fill the entire web view container.
            .webViewElementFullscreenBehavior(.enabled)

            // Links displaying the find-and-replace interface to the browser
            // manager's `findNavigatorIsPresented` property.
            .findNavigator(isPresented: $browserManager.findNavigatorIsPresented)

            // Opens a URL when someone initiates link navigation.
            .onChange(of: browserManager.urlToOpen) { _, newValue in
                if let newValue {
                    openURL(newValue)
                }
            }

            // Listens for navigation events and presents an alert on error.
            .task(id: browserManager.page.url) {
                if browserManager.page.url != nil {
                    do {
                        for try await event in browserManager.page.navigations {
                            print(event)
                        }
                    } catch {
                        self.isPresented = true
                        self.error = error
                    }
                }
            }

            // A navigation error alert.
            .alert(browserManager.page.url?.absoluteString ?? "", isPresented: $isPresented) {
                Button(role: .close) {
                    self.isPresented.toggle()
                }
            } message: {
                if let error {
                    Text(error.localizedDescription)
                }
            }

            // The menu shown when a link is secondary-clicked in macOS.
            #if os(macOS)
            .webViewContextMenu { value in
                if let linkURL = value.linkURL {
                    Button {
                        browserManager.urlToOpen = value.linkURL
                    } label: {
                        Label("Open Link", systemImage: "arrow.up.right")
                    }

                    Button {
                        openURL(linkURL, prefersInApp: false)
                    } label: {
                        Label("Open in External Browser", systemImage: "safari")
                    }
                }
            }
            #endif
    }
}

// MARK: - Previews

#Preview() {
    let manager = BrowserManager()
    manager.navigateTo(URL(string: "https://www.apple.com")!)
    return BrowserView()
        .frame(minWidth: 1200, maxHeight: .infinity)
        .environment(manager)
}

#Preview("Private Window") {
    let manager = BrowserManager(privateBrowsingEnabled: true)
    manager.navigateTo(URL(string: "https://www.apple.com")!)
    return BrowserView()
        .frame(minWidth: 1200, maxHeight: .infinity)
        .environment(manager)
}
