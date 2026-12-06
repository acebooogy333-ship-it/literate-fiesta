/*
See the LICENSE.txt file for this sample’s licensing information.

Abstract:
A URL address bar with a session privacy icon.
*/

import SwiftUI
import WebKit

/// A URL text field with an icon indicating session privacy status.
struct AddressFieldAndIcon: View {
    @Environment(BrowserManager.self) private var browserManager

    var body: some View {
        @Bindable var browserManager = browserManager

        HStack(alignment: .center) {
            // The icon displayed in the URL address bar.
            Image(systemName: "globe")
                .foregroundStyle(.secondary)
                .padding(.leading, 5)

            // The field where a user can enter a web address.
            TextField("Enter website address", text: $browserManager.displayUrl)
                .textContentType(.URL)
                .textFieldStyle(.plain)
                .disableAutocorrection(true)
                .frame(minWidth: 300)
                .padding(.horizontal, 5)
                .onSubmit {
                    navigate()
                }
        }
        // Updates the address bar URL when the app loads a new page.
        .onChange(of: browserManager.page.url) { _, newValue in
            browserManager.displayUrl = newValue?.absoluteString ?? ""
        }
    }

    // Navigates to the new address entered.
    private func navigate() {
        let trimmed = browserManager.displayUrl.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        browserManager.navigateTo(trimmed)
    }
}

// Displays the address bar in the toolbar.
struct BrowserAddressBar: ToolbarContent {
    #if os(macOS)
    private let toolbarPlacement: ToolbarItemPlacement = .principal
    #else
    private let toolbarPlacement: ToolbarItemPlacement = .bottomBar
    #endif

    var body: some ToolbarContent {
        ToolbarItem(placement: toolbarPlacement) {
            AddressFieldAndIcon()
        }
    }
}
