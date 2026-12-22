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
import Combine
import Foundation
import SwiftUI
import proton_app_uniffi

/// Drives the avatar button in the mailbox toolbar and the account switcher it opens.
///
/// Proton's real account manager handles several accounts and lives in a private package. This one shows the
/// signed-in account and signs out of it.
@MainActor
public final class AccountManagerCoordinator: ObservableObject {
    /// Initials of the primary account, read from the SDK. `nil` until loaded, or when there is no account.
    @Published public private(set) var initials: String?
    @Published private(set) var name = ""
    @Published private(set) var email = ""

    public let appContext: MailSession
    public let accountAuthCoordinator: AccountAuthCoordinator

    /// Fires when the avatar is tapped. `withAccountManagerSwitcher` turns it into `isPresented = true`.
    let switcherRequests = PassthroughSubject<Void, Never>()

    private var hasLoadedInitials = false

    public init(appContext: MailSession, accountAuthCoordinator: AccountAuthCoordinator) {
        self.appContext = appContext
        self.accountAuthCoordinator = accountAuthCoordinator
    }

    /// The circular avatar for the toolbar. Tapping it opens the account switcher sheet.
    public func avatarView() -> some View {
        AccountAvatarButton(coordinator: self)
    }

    func requestSwitcher() {
        switcherRequests.send(())
    }

    func loadInitialsIfNeeded() async {
        guard !hasLoadedInitials else { return }
        hasLoadedInitials = true

        let session = appContext
        if case .ok(let account) = await session.getPrimaryAccount(), let account {
            let details = account.details()
            name = details.name
            email = details.email
            let text = details.avatarInformation.text
            initials = text.isEmpty ? nil : text
        }
    }
}
