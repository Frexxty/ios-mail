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

/// Human verification handler passed to `createMailSession(hvNotifier:)`.
///
/// Proton's real coordinator shows the human verification web challenge. That flow lives in a private
/// package, so this one cancels every challenge. The SDK then fails the request that asked for it.
public final class AccountChallengeCoordinator: ChallengeNotifier, @unchecked Sendable {
    public let apiConfig: ApiConfig
    public let appDetails: AppDetails

    public init(apiConfig: ApiConfig, appDetails: AppDetails) {
        self.apiConfig = apiConfig
        self.appDetails = appDetails
    }

    public func onChallenge(server: ChallengeServer, payload: ChallengePayload) async -> ChallengeResponse {
        .cancelled
    }
}
