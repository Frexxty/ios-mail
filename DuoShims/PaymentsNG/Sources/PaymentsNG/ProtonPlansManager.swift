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
import proton_app_uniffi

/// Stub plans manager. Purchases and subscription lookups throw `PaymentsUnavailableError`.
public final class ProtonPlansManager: @unchecked Sendable {
    private let plansComposer: PlansComposerProviding
    private let rustSession: MailUserSession

    public init(plansComposer: PlansComposerProviding, rustSession: MailUserSession) {
        self.plansComposer = plansComposer
        self.rustSession = rustSession
    }

    public convenience init(rustSession: MailUserSession) {
        self.init(plansComposer: PlansComposerRust(rustSession: rustSession), rustSession: rustSession)
    }

    /// Would buy the App Store product with this identifier. Always throws in this build.
    public func purchase(productId: String) async throws {
        throw PaymentsUnavailableError()
    }

    /// Would return the user's current subscription. Always throws in this build.
    public func getCurrentPlan() async throws -> CurrentSubscriptionResponse {
        throw PaymentsUnavailableError()
    }
}
