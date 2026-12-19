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

/// Thrown by every PaymentsNG call that would need StoreKit or the Proton payments API.
/// This build uses a local stand-in for Proton's private payments package, so it can't load plans
/// or buy anything.
public struct PaymentsUnavailableError: LocalizedError, Equatable, Sendable {
    public init() {}

    public var errorDescription: String? {
        "Payments aren't available in this build (private Proton payments package)."
    }
}

/// Errors a purchase can end with. The app matches on `.transactionCancelledByUser`.
public enum ProtonPlansManagerError: Error, Equatable, Sendable {
    case transactionCancelledByUser
    case transactionUnknownError
}
