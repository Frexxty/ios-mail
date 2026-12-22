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

/// Thrown by the parts of `AccountAuthCoordinator` that need Proton's private account code.
public struct AccountLoginUnavailableError: LocalizedError, Sendable {
    public init() {}

    public var errorDescription: String? {
        "This isn't available in this build: it needs Proton's private AccountLogin package."
    }
}

/// Owns the signed-in account state for the app.
///
/// Proton's real coordinator lives in a private package. This one covers a single account: it restores the stored
/// session at launch, shows `SignInScreen` when nobody is signed in, and signs out. The authentication itself
/// (SRP, two-factor, key unlocking, session storage) is the public Rust SDK's `LoginFlow`.
public final class AccountAuthCoordinator: ObservableObject, @unchecked Sendable {
    @Published public var primaryAccountSession: StoredSession?

    /// Gives the sign-in screen a log file to share. Unused here, kept for API compatibility.
    public var logFileUrlProvider: (() throws -> URL)?

    public let productName: String
    public let appContext: MailSession

    private var accountsWatchHandle: WatchHandle?
    /// Whether the app is showing an account. Account changes during a half-finished sign-in are ignored.
    private var isSignedIn = false

    public init(productName: String, appContext: MailSession) {
        self.productName = productName
        self.appContext = appContext
        self.primaryAccountSession = nil
    }

    /// The stored session to restore at launch, or `nil` when nobody finished signing in.
    public func primaryAccountSignedInSession() -> StoredSession? {
        startWatchingAccounts()

        guard case .ok(let account) = appContext.getPrimaryAccountBlocking(), let account,
            case .loggedIn(let sessionIDs) = account.state(), let sessionID = sessionIDs.first,
            case .ok(let session) = appContext.getSessionBlocking(sessionId: sessionID)
        else {
            return nil
        }
        isSignedIn = session != nil
        return session
    }

    /// Turns a finished login flow into the app's active session.
    @MainActor
    func completeSignIn(flow: LoginFlow) async throws {
        switch await appContext.toUserSession(ffiFlow: flow) {
        case .ok:
            break
        case .error(let error):
            throw SignInError.session(error)
        }

        guard case .ok(let userID) = flow.userId(), case .ok(let sessionID) = flow.sessionId(),
            case .ok(let session) = await appContext.getSession(sessionId: sessionID), let session
        else {
            throw SignInError.missingSession
        }

        _ = await appContext.setPrimaryAccount(userId: userID)
        startWatchingAccounts()
        isSignedIn = true
        primaryAccountSession = session
    }

    /// Removes accounts that never finished signing in, for example because the app was closed at the two-factor
    /// step. The SDK allows one session per account and would reject the next sign-in as a duplicate.
    @MainActor
    func removeUnfinishedAccounts() async {
        guard !isSignedIn, case .ok(let accounts) = await appContext.getAccounts() else { return }
        for account in accounts {
            if case .loggedIn = account.state() { continue }
            _ = await appContext.deleteAccount(userId: account.userId())
        }
    }

    /// Signs out and deletes the account's local data.
    @MainActor
    public func signOutPrimaryAccount() async throws {
        guard case .ok(let account) = await appContext.getPrimaryAccount(), let account else {
            isSignedIn = false
            primaryAccountSession = nil
            return
        }
        if case .error(let error) = await appContext.logoutAccount(userId: account.userId()) {
            throw SignInError.session(error)
        }
        isSignedIn = false
        primaryAccountSession = nil
    }

    /// The SDK drops the account when Proton revokes the session, and `signOutAll` (too many wrong PINs) drops it
    /// without going through this class. Both have to bring the sign-in screen back.
    private func startWatchingAccounts() {
        guard accountsWatchHandle == nil else { return }
        Task { @MainActor [weak self] in
            guard let self, self.accountsWatchHandle == nil else { return }
            let callback = AccountsChangedCallback { [weak self] in
                Task { @MainActor in await self?.clearSessionIfSignedOut() }
            }
            if case .ok(let watched) = await self.appContext.watchAccounts(callback: callback) {
                self.accountsWatchHandle = watched.handle
            }
        }
    }

    @MainActor
    private func clearSessionIfSignedOut() async {
        guard isSignedIn, case .ok(let accounts) = await appContext.getAccounts() else { return }
        let hasSignedInAccount = accounts.contains { account in
            if case .loggedIn = account.state() { true } else { false }
        }
        if !hasSignedInAccount {
            isSignedIn = false
            primaryAccountSession = nil
        }
    }

    /// Moving sessions from the legacy app goes through the private login flow, so this always throws.
    public func migrateLegacySessions(migrationPayloads: [MigrationData]) async throws {
        throw AccountLoginUnavailableError()
    }

    /// The screen shown when nobody is signed in.
    @MainActor
    public func accountView() -> some View {
        SignInScreen(coordinator: self)
    }

    /// The registered security keys (FIDO2) screen in Settings.
    @MainActor
    public func securityKeyListView(userSettings: UserSettings) -> some View {
        AccountFeatureUnavailableView(
            title: "Security keys",
            message: "Managing security keys isn't available in this build. You can do it at account.proton.me."
        )
    }

    /// For SwiftUI previews and tests. Its `MailSession` has no Rust object behind it, so don't call into it.
    public static func mock() -> AccountAuthCoordinator {
        AccountAuthCoordinator(productName: "mail", appContext: MailSession(noPointer: .init()))
    }
}

private final class AccountsChangedCallback: LiveQueryCallback, @unchecked Sendable {
    private let onChange: @Sendable () -> Void

    init(onChange: @escaping @Sendable () -> Void) {
        self.onChange = onChange
    }

    func onUpdate() {
        onChange()
    }
}
