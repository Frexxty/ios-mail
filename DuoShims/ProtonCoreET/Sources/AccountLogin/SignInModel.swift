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
import proton_app_uniffi

/// What can go wrong between typing a password and having a mail session.
enum SignInError: LocalizedError {
    case start(ProtonError)
    case login(LoginError)
    case session(UserSessionError)
    case missingSession
    case newPasswordRequired
    case securityKeyOnly

    var errorDescription: String? {
        switch self {
        case .start(.network), .session(.other(.network)):
            "No connection to Proton. Check your internet connection and try again."
        case .start(let error):
            "Couldn't start signing in: \(error)"
        case .login(let error):
            Self.message(for: error)
        case .session(let error):
            "Signed in, but the mailbox couldn't be opened: \(error)"
        case .missingSession:
            "Signed in, but the session couldn't be found on this device. Close the app and open it again."
        case .newPasswordRequired:
            "This account has a temporary password. Sign in at account.proton.me to set a new one, then come back."
        case .securityKeyOnly:
            "This account only uses a security key, which this build doesn't support. Add an authenticator app at account.proton.me."
        }
    }

    private static func message(for error: LoginError) -> String {
        switch error {
        case .invalidCredentials:
            "Wrong username or password."
        case .incorrect2FaCode:
            "Wrong two-factor code."
        case .cantUnlockUserKey:
            "That password doesn't unlock the mailbox."
        case .duplicateSession:
            "This account is already signed in."
        case .noLogin:
            "Proton doesn't allow this account to sign in here."
        case .flowLogin(let apiError), .flowTotp(let apiError), .userFetch(let apiError), .settingsFetch(let apiError),
            .addressFetch(let apiError), .keySecretSaltFetch(let apiError):
            message(for: apiError)
        default:
            "Couldn't sign in: \(error)"
        }
    }

    private static func message(for error: UserApiServiceError) -> String {
        switch error {
        case .networkFailure:
            "No connection to Proton. Check your internet connection and try again."
        case .badRequest(let text), .unauthorized(let text), .forbidden(let text), .notFound(let text),
            .unprocessableEntity(let text), .tooManyRequests(let text), .internalServerError(let text),
            .notImplemented(let text), .badGateway(let text), .serviceUnavailable(let text),
            .otherHttpError(_, let text), .`internal`(let text):
            serverMessage(in: text)
        }
    }

    /// The SDK formats Proton's API errors as `8002: Some("Incorrect login credentials") (None)`.
    /// Returns the readable part, or the whole text when it has another shape.
    static func serverMessage(in text: String) -> String {
        guard let start = text.range(of: "Some(\""),
            let end = text.range(of: "\")", range: start.upperBound..<text.endIndex)
        else {
            return text.isEmpty ? "Proton refused the request." : text
        }
        return String(text[start.upperBound..<end.lowerBound])
    }
}

/// Drives the Rust SDK's `LoginFlow`: credentials, then a two-factor code and a mailbox password if the account
/// has them. Passwords stay in the text fields and go straight to the SDK; nothing here stores or logs them.
@MainActor
final class SignInModel: ObservableObject {
    enum Step: Equatable {
        case credentials
        case twoFactorCode
        case mailboxPassword
    }

    @Published private(set) var step: Step = .credentials
    @Published private(set) var isBusy = false
    @Published var errorMessage: String?
    @Published var username = ""
    @Published var password = ""
    @Published var twoFactorCode = ""
    @Published var mailboxPassword = ""

    private let coordinator: AccountAuthCoordinator
    private var flow: LoginFlow?

    init(coordinator: AccountAuthCoordinator) {
        self.coordinator = coordinator
    }

    var canSubmit: Bool {
        guard !isBusy else { return false }
        return switch step {
        case .credentials: !trimmedUsername.isEmpty && !password.isEmpty
        case .twoFactorCode: trimmedCode.count >= 6
        case .mailboxPassword: !mailboxPassword.isEmpty
        }
    }

    private var trimmedUsername: String { username.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var trimmedCode: String { twoFactorCode.filter { !$0.isWhitespace } }

    func submit() {
        guard canSubmit else { return }
        isBusy = true
        errorMessage = nil
        Task {
            do {
                try await submitCurrentStep()
            } catch {
                errorMessage = error.localizedDescription
                await recoverFromError()
            }
            isBusy = false
        }
    }

    /// Leaves the two-factor or mailbox password step and drops the half-finished session.
    func startOver() {
        guard !isBusy else { return }
        isBusy = true
        errorMessage = nil
        Task {
            await discardFlow()
            isBusy = false
        }
    }

    private func submitCurrentStep() async throws {
        switch step {
        case .credentials:
            await coordinator.removeUnfinishedAccounts()
            let flow = try await makeFlow()
            self.flow = flow
            if case .error(let error) = await flow.login(username: trimmedUsername, password: password, userBehavior: nil) {
                if case .duplicateSession = error, coordinator.activateStoredSession() {
                    password = ""
                    return
                }
                throw SignInError.login(error)
            }
            password = ""
            try await advance(flow)
        case .twoFactorCode:
            guard let flow else { throw SignInError.login(.invalidState) }
            let code = trimmedCode
            twoFactorCode = ""
            if case .error(let error) = await flow.submitTotp(code: code) {
                throw SignInError.login(error)
            }
            try await advance(flow)
        case .mailboxPassword:
            guard let flow else { throw SignInError.login(.invalidState) }
            let secondPassword = mailboxPassword
            mailboxPassword = ""
            if case .error(let error) = await flow.submitMailboxPassword(mailboxPassword: secondPassword) {
                throw SignInError.login(error)
            }
            try await advance(flow)
        }
    }

    private func makeFlow() async throws -> LoginFlow {
        switch await coordinator.appContext.newLoginFlow() {
        case .ok(let flow):
            return flow
        case .error(let error):
            throw SignInError.start(error)
        }
    }

    private func advance(_ flow: LoginFlow) async throws {
        if flow.isLoggedIn() {
            try await coordinator.completeSignIn(flow: flow)
        } else if flow.isAwaiting2fa() {
            if case .ok(.fido2) = await flow.tfaMethods() {
                throw SignInError.securityKeyOnly
            }
            step = .twoFactorCode
        } else if flow.isAwaitingMailboxPassword() {
            step = .mailboxPassword
        } else if flow.isAwaitingNewPassword() {
            throw SignInError.newPasswordRequired
        } else {
            throw SignInError.login(.invalidState)
        }
    }

    /// After a wrong code or mailbox password the flow usually still waits for another try. If it doesn't,
    /// the only way on is a fresh sign-in.
    private func recoverFromError() async {
        let canRetry =
            switch step {
            case .credentials: false
            case .twoFactorCode: flow?.isAwaiting2fa() == true
            case .mailboxPassword: flow?.isAwaitingMailboxPassword() == true
            }
        if !canRetry {
            await discardFlow()
        }
    }

    private func discardFlow() async {
        if let flow, case .ok(let userID) = flow.userId() {
            _ = await coordinator.appContext.deleteAccount(userId: userID)
        }
        flow = nil
        twoFactorCode = ""
        mailboxPassword = ""
        step = .credentials
    }
}
