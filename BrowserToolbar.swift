/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
Toolbar controls for browser navigation, sharing, and exporting.
*/

import SwiftUI
import UniformTypeIdentifiers
import WebKit

/// Adds the browser toolbar and file exporter to a view.
struct BrowserToolbar: ViewModifier {
    @Environment(BrowserManager.self) private var browserManager
    @State private var contentTypes: [UTType] = []
    @State private var showFileExporter = false

    func body(content: Content) -> some View {
        content
            .toolbar {
                // The address bar and privacy icon.
                BrowserAddressBar()

                // Website and window controls.
                BrowserToolbarControls(
                    contentTypes: $contentTypes,
                    showFileExporter: $showFileExporter
                )
            }

            // Hides the standard back button as well as disables swipes
            // out of the web view.
            .navigationBarBackButtonHidden()

            // Exports the current webpage to a file.
            .fileExporter(
                isPresented: $showFileExporter,
                item: browserManager.page,
                contentTypes: contentTypes,
                defaultFilename: browserManager.page.title
            ) { result in
                switch result {
                case .success(let file):
                    print("Exported to: \(file.absoluteString)")
                case .failure(let error):
                    print("Export failed: \(error.localizedDescription)")
                }
            }
    }
}

/// The browser's navigation and action toolbar controls.
struct BrowserToolbarControls: ToolbarContent {
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(BrowserManager.self) private var browserManager
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openWindow) private var openWindow
    @Environment(\.supportsMultipleWindows) private var supportsMultipleWindows
    @Binding var contentTypes: [UTType]
    @Binding var showFileExporter: Bool

    var body: some ToolbarContent {

        // Navigation controls.
        ToolbarItemGroup(placement: .navigation) {
            toggleSidebarButton
            backButton
            forwardButton
        }

        // Action controls.
        ToolbarItemGroup(placement: .primaryAction) {
            reloadButton
            findOnPageButton
            openInNewWindowButton
            #if os(macOS)
            openInNewPrivateWindowButton
            #endif
            shareAndExportMenu
        }
    }

    // MARK: - View Helpers

    // Dismisses the browser to show the sidebar on compact displays.
    @ViewBuilder
    private var toggleSidebarButton: some View {
        if horizontalSizeClass == .compact {
            Button {
                dismiss()
            } label: {
                Label("Sidebar", systemImage: "sidebar.leading")
            }
        }
    }

    // Navigates back, with a menu of recent pages.
    private var backButton: some View {
        Menu {
            ForEach(browserManager.backList.reversed()) { item in
                Button(item.title ?? item.url.absoluteString) {
                    browserManager.navigateTo(item)
                }
            }
        } label: {
            Label("Back", systemImage: "chevron.left")
        } primaryAction: {
            // Navigates back in history.
            if let last = browserManager.backList.last {
                browserManager.navigateTo(last)
            }
        }
        .disabled(browserManager.backList.isEmpty)
        .menuIndicator(.hidden)
    }

    // Navigates forward, with a menu of recent pages.
    private var forwardButton: some View {
        Menu {
            ForEach(browserManager.forwardList.reversed()) { item in
                Button(item.title ?? item.url.absoluteString) {
                    browserManager.navigateTo(item)
                }
            }
        } label: {
            Label("Forward", systemImage: "chevron.right")
        } primaryAction: {
            // Navigates forward in history.
            if let first = browserManager.forwardList.first {
                browserManager.navigateTo(first)
            }
        }
        .disabled(browserManager.forwardList.isEmpty)
        .menuIndicator(.hidden)
    }

    // Reloads the current webpage.
    private var reloadButton: some View {
        Button {
            browserManager.page.reload()
        } label: {
            Label("Reload", systemImage: "arrow.clockwise")
        }
        .disabled(browserManager.page.url == nil)
    }

    // Toggles the find-and-replace navigator to search the page.
    private var findOnPageButton: some View {
        Button {
            browserManager.findNavigatorIsPresented.toggle()
        } label: {
            Label("Find", systemImage: "magnifyingglass")
        }
        .disabled(browserManager.page.url == nil)
    }

    // Opens the current page in a new window.
    @ViewBuilder
    private var openInNewWindowButton: some View {
        if supportsMultipleWindows {
            Button {
                if let request = browserManager.currentRequest {
                    openWindow(value: request)
                } else {
                    openWindow(id: "New Window")
                }
            } label: {
                Label("Open in New Window", systemImage: "plus.square.on.square")
            }
        }
    }

    // Opens the current page in a new private window.
    @ViewBuilder
    private var openInNewPrivateWindowButton: some View {
        if supportsMultipleWindows {
            Button {
                openWindow(id: "Private Window", value: browserManager.currentRequest)
            } label: {
                Label("Open in New Private Window", systemImage: "plus.square.on.square.fill")
            }
        }
    }

    // The list of share and export options for the current webpage.
    private var shareAndExportMenu: some View {
        Menu {
            // Create the share sheet menu item.
            ShareLink(item: browserManager.page, preview: SharePreview(browserManager.page.title))

            // Create a menu item that copies the URL to the clipboard.
            if let url = browserManager.page.url {
                Button {
                    browserManager.copyToPasteboard(url)
                } label: {
                    Label("Copy Address", systemImage: "doc.on.doc")
                }
            }

            // Create the export menu.
            Menu {
                ForEach(WebPage.exportedContentTypes(), id: \.self) { type in
                    Button("Save as \(type.localizedDescription ?? type.description)") {
                        contentTypes = [type]
                        showFileExporter = true
                    }
                }
            } label: {
                Label("Export", systemImage: "square.and.arrow.up")
            }
        } label: {
            Label("Share", systemImage: "square.and.arrow.up")
        }
        .disabled(browserManager.page.url == nil)
    }
}

extension View {
    func browserToolbar() -> some View {
        modifier(BrowserToolbar())
    }
}
