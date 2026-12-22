// Copyright (c) 2026 Proton Technologies AG
//
// This file is part of Proton Mail.
//
// Proton Mail is free software: you can redistribute it and/or modify
// it under the terms of the GNU General Public License as published by
// the Free Software Foundation, either version 3 of the License, or
// (at your option) any later version.
//
// Proton Mail is distributed in the hope that it will be useful,
// but WITHOUT ANY WARRANTY; without even the implied warranty of
// MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
// GNU General Public License for more details.
//
// You should have received a copy of the GNU General Public License
// along with Proton Mail. If not, see https://www.gnu.org/licenses/.

import Foundation
import SwiftUI
import UIKit
import WebKit
import proton_app_uniffi

/// Human verification handler passed to `createMailSession(hvNotifier:)`.
///
/// When Proton's server asks for human verification (usually a CAPTCHA), the SDK hands over the address of
/// Proton's own verification page. This shows that page in a sheet, the person solves it, and the token the page
/// returns goes back to the SDK. Nothing is solved or skipped automatically.
///
/// The page's message format comes from Proton's public protoncore_ios repository (HumanVerification).
public final class AccountChallengeCoordinator: ChallengeNotifier, @unchecked Sendable {
    public let apiConfig: ApiConfig
    public let appDetails: AppDetails

    public init(apiConfig: ApiConfig, appDetails: AppDetails) {
        self.apiConfig = apiConfig
        self.appDetails = appDetails
    }

    public func onChallenge(server: ChallengeServer, payload: ChallengePayload) async -> ChallengeResponse {
        guard let url = Self.pageURL(base: payload.base(), path: payload.path(), query: payload.query()) else {
            return .failure
        }
        return await ChallengePresenter.present(url: url)
    }

    static func pageURL(base: String, path: String, query: [Query]) -> URL? {
        guard var components = URLComponents(string: base), components.scheme == "https" else { return nil }
        components.path = path

        var items = query.map { URLQueryItem(name: $0.key, value: $0.val) }
        if !items.contains(where: { $0.name == "embed" }) {
            items.append(URLQueryItem(name: "embed", value: "true"))
        }
        components.queryItems = items
        return components.url
    }
}

@MainActor
private enum ChallengePresenter {
    static func present(url: URL) async -> ChallengeResponse {
        guard let presenter = topViewController() else { return .failure }

        return await withCheckedContinuation { continuation in
            let controller = ChallengeViewController(url: url) { response in
                continuation.resume(returning: response)
            }
            let navigation = UINavigationController(rootViewController: controller)
            navigation.isModalInPresentation = true
            presenter.present(navigation, animated: true)
        }
    }

    private static func topViewController() -> UIViewController? {
        let scenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        let scene = scenes.first { $0.activationState == .foregroundActive } ?? scenes.first
        let window = scene?.windows.first { $0.isKeyWindow } ?? scene?.windows.first
        var top = window?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }
}

/// The messages Proton's verification page posts to the `iOS` script handler.
struct ChallengeMessage: Decodable, Equatable {
    struct Payload: Decodable, Equatable {
        let token: String?
        let type: String?
    }

    let type: String
    let payload: Payload?

    static func decode(_ body: Any) -> ChallengeMessage? {
        guard let string = body as? String else { return nil }
        return try? JSONDecoder().decode(ChallengeMessage.self, from: Data(string.utf8))
    }

    /// The response that ends the challenge, or `nil` for messages that don't (LOADED, RESIZE, NOTIFICATION, ERROR).
    var response: ChallengeResponse? {
        switch type {
        case "HUMAN_VERIFICATION_SUCCESS":
            guard let token = payload?.token, let tokenType = payload?.type else { return .failure }
            return .success(token: token, ttype: tokenType)
        case "CLOSE":
            return .cancelled
        default:
            return nil
        }
    }
}

@MainActor
private final class ChallengeViewController: UIViewController, WKScriptMessageHandler {
    private static let scriptHandlerName = "iOS"

    private let url: URL
    private var completion: ((ChallengeResponse) -> Void)?
    private var webView: WKWebView?

    init(url: URL, completion: @escaping (ChallengeResponse) -> Void) {
        self.url = url
        self.completion = completion
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Human verification"
        view.backgroundColor = .systemBackground
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            systemItem: .cancel,
            primaryAction: UIAction { [weak self] _ in self?.finish(with: .cancelled) }
        )

        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.userContentController.add(self, name: Self.scriptHandlerName)

        let webView = WKWebView(frame: view.bounds, configuration: configuration)
        webView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.addSubview(webView)
        webView.load(URLRequest(url: url))
        self.webView = webView
    }

    func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
        guard let response = ChallengeMessage.decode(message.body)?.response else { return }
        finish(with: response)
    }

    private func finish(with response: ChallengeResponse) {
        guard let completion else { return }
        self.completion = nil
        // The user content controller retains its handler, so remove it to break the cycle.
        webView?.configuration.userContentController.removeScriptMessageHandler(forName: Self.scriptHandlerName)
        dismiss(animated: true) {
            completion(response)
        }
    }
}
