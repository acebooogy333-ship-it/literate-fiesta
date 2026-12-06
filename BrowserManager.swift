import SwiftUI
import WebKit

@Observable
final class BrowserManager {
    let page: WebPage
    let privateBrowsingEnabled: Bool

    var displayUrl = ""
    var findNavigatorIsPresented = false
    var urlToOpen: URL?
    var currentRequest: URL?

    var backList: [WebPage.BackForwardList.Item] {
        page.backForwardList.backList
    }

    var forwardList: [WebPage.BackForwardList.Item] {
        page.backForwardList.forwardList
    }

    init(privateBrowsingEnabled: Bool = false) {
        self.privateBrowsingEnabled = privateBrowsingEnabled

        var configuration = WebPage.Configuration()
        configuration.websiteDataStore = privateBrowsingEnabled ? .nonPersistent() : .default()

        let navigationHandler = NavigationPolicyHandler()
        page = WebPage(configuration: configuration, navigationDecider: navigationHandler)

        navigationHandler.onRequestIntercepted = { [weak self] request in
            self?.currentRequest = request.url
        }
        navigationHandler.onOpenURL = { [weak self] url in
            self?.urlToOpen = url
        }
    }

    func navigateTo(_ urlString: String) {
        let urlString = addProtocolIfNecessary(to: urlString)
        guard let url = URL(string: urlString) else { return }
        page.load(URLRequest(url: url))
    }

    func navigateTo(_ url: URL) {
        page.load(url)
    }

    func navigateTo(_ item: WebPage.BackForwardList.Item) {
        page.load(item)
    }

    func openURL(_ url: URL) {
        page.load(url)
    }

    func copyToPasteboard(_ url: URL) {
        #if os(macOS)
        NSPasteboard.general.clearContents()
        NSPasteboard.general.setData(url.dataRepresentation, forType: .URL)
        #else
        UIPasteboard.general.url = url
        #endif
    }

    private func addProtocolIfNecessary(to address: String) -> String {
        let trimmed = address.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.contains("://") ? trimmed : "https://\(trimmed)"
    }
}

private final class NavigationPolicyHandler: WebPage.NavigationDeciding {
    var onRequestIntercepted: ((URLRequest) -> Void)?
    var onOpenURL: ((URL) -> Void)?

    func decidePolicy(
        for action: WebPage.NavigationAction,
        preferences: inout WebPage.NavigationPreferences
    ) async -> WKNavigationActionPolicy {
        onRequestIntercepted?(action.request)

        if action.navigationType == .linkActivated {
            if let url = action.request.url {
                onOpenURL?(url)
            }
            return .cancel
        }

        return .allow
    }

    func decidePolicy(for response: WebPage.NavigationResponse) async -> WKNavigationResponsePolicy {
        .allow
    }
}
