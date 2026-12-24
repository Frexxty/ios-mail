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
import StoreKit
import proton_app_uniffi

/// Gives the plans composer access to the payments API.
public protocol RemoteManagerProviding {}

/// Loads Proton plans and matches them to App Store products.
public protocol PlansComposerProviding {
    var hasData: Bool { get }

    func getStoreProducts(_ plans: [String]) async throws -> [Product]
    func fetchProtonPlans() async throws -> AvailablePlans
    func matchPlanToStoreProduct(_ productId: String) -> ComposedPlan?
    func fetchAvailablePlans() async throws -> [ComposedPlan]
    func updateRemoteManager(remoteManager: any RemoteManagerProviding)
    func fetchCurrentSubscription() async throws -> CurrentSubscriptionResponse
}

/// Stub plans composer. It never calls StoreKit or the API: every fetch throws
/// `PaymentsUnavailableError` and it never has data.
public final class PlansComposerRust: PlansComposerProviding, @unchecked Sendable {
    private let rustSession: MailUserSession

    public init(rustSession: MailUserSession) {
        self.rustSession = rustSession
    }

    public var hasData: Bool {
        false
    }

    public func getStoreProducts(_ plans: [String]) async throws -> [Product] {
        throw PaymentsUnavailableError()
    }

    public func fetchProtonPlans() async throws -> AvailablePlans {
        throw PaymentsUnavailableError()
    }

    public func matchPlanToStoreProduct(_ productId: String) -> ComposedPlan? {
        nil
    }

    public func fetchAvailablePlans() async throws -> [ComposedPlan] {
        throw PaymentsUnavailableError()
    }

    public func updateRemoteManager(remoteManager: any RemoteManagerProviding) {}

    public func fetchCurrentSubscription() async throws -> CurrentSubscriptionResponse {
        throw PaymentsUnavailableError()
    }
}
