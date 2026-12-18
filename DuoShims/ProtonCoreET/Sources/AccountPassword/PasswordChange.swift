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

import AccountLogin
import Foundation
import SwiftUI
import proton_app_uniffi

/// Settings > Change password. Proton's real flow walks through the current password, 2FA and the new
/// password. It lives in a private package, so every step here is one screen saying it isn't available.
public enum PasswordChange {
    public enum Mode {
        /// One password for login and mailbox.
        case singlePassword(MailUserSession)
        /// Two-password mode: the login password.
        case loginPassword(MailUserSession)
        /// Two-password mode: the mailbox password.
        case mailboxPassword(MailUserSession)
    }

    /// One step of the flow. Settings pushes it as a navigation route, so it is `Hashable` by identity.
    public struct State: Hashable {
        public let mode: Mode
        /// Called with the next step, or `nil` when the flow ends and Settings should pop back.
        public let onNavigate: @MainActor (State?) -> Void
        private let id: UUID

        public init(mode: Mode, onNavigate: @escaping @MainActor (State?) -> Void) {
            self.mode = mode
            self.onNavigate = onNavigate
            self.id = UUID()
        }

        public static func == (lhs: State, rhs: State) -> Bool {
            lhs.id == rhs.id
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(id)
        }
    }

    @MainActor
    public static func view(from state: State) -> some View {
        AccountFeatureUnavailableView(
            title: state.mode.title,
            message: "Changing your password isn't available in this build: it needs Proton's private AccountPassword package."
        )
    }
}

private extension PasswordChange.Mode {
    var title: String {
        switch self {
        case .singlePassword:
            "Change password"
        case .loginPassword:
            "Change login password"
        case .mailboxPassword:
            "Change mailbox password"
        }
    }
}

extension MailUserSession {
    /// `true` when the account uses two-password mode (a separate mailbox password).
    /// Reads the password mode from the user settings; `false` if they can't be loaded.
    public func hasMailboxPassword() async -> Bool {
        guard case .ok(let settings) = await userSettings() else {
            return false
        }
        return settings.password.mode == 2
    }
}
