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

import Combine
import Foundation
import SwiftUI
import proton_app_uniffi

/// Thrown by the parts of `AccountAuthCoordinator` that need Proton's private sign-in code.
public struct AccountLoginUnavailableError: LocalizedError, Sendable {
    public init() {}

    public var errorDescription: String? {
        "Sign-in isn't available in this build: it needs Proton's private AccountLogin package."
    }
}

/// Owns the signed-in account state for the app.
///
/// Proton's real coordinator runs the sign-in, sign-up and multi-account flows. Those live in a private
/// package, so in this build nobody can sign in: `primaryAccountSession` stays `nil`, and the views show
/// a short notice instead of a form. It never asks for credentials.
public final class AccountAuthCoordinator: ObservableObject, @unchecked Sendable {
    /// The session of the primary account. Stays `nil` because sign-in isn't available.
    @Published public var primaryAccountSession: StoredSession?

    /// Gives the sign-in screen a log file to share. Unused here, kept for API compatibility.
    public var logFileUrlProvider: (() throws -> URL)?

    public let productName: String
    public let appContext: MailSession

    public init(productName: String, appContext: MailSession) {
        self.productName = productName
        self.appContext = appContext
        self.primaryAccountSession = nil
    }

    /// The stored session to restore at launch. Always `nil`: this build can't create sessions.
    public func primaryAccountSignedInSession() -> StoredSession? {
        nil
    }

    /// Moving sessions from the legacy app goes through the private login flow, so this always throws.
    public func migrateLegacySessions(migrationPayloads: [MigrationData]) async throws {
        throw AccountLoginUnavailableError()
    }

    /// The screen shown when nobody is signed in.
    @MainActor
    public func accountView() -> some View {
        SignInUnavailableScreen()
    }

    /// The registered security keys (FIDO2) screen in Settings.
    @MainActor
    public func securityKeyListView(userSettings: UserSettings) -> some View {
        AccountFeatureUnavailableView(
            title: "Security keys",
            message: "Managing security keys isn't available in this build: it needs Proton's private AccountLogin package."
        )
    }

    /// For SwiftUI previews and tests. Its `MailSession` has no Rust object behind it, so don't call into it.
    public static func mock() -> AccountAuthCoordinator {
        AccountAuthCoordinator(productName: "mail", appContext: MailSession(noPointer: .init()))
    }
}
