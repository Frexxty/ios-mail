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

// Hand-written additions to the proton_app_uniffi package. Proton's internal SDK distribution ships Swift
// helpers next to the generated bindings, and the app uses some of them from files that only import
// proton_app_uniffi. The public ProtonMail/clients repository doesn't contain them, so this fork adds the few
// the app needs. scripts/duo/build-app.sh copies this file into the package before building.

import Foundation

/// Proton API error codes the app checks for. Values come from
/// project/mail/rust/api/mail-api-session/src/consts.rs in ProtonMail/clients.
public enum ProtonErrorCode {
    /// "Does not exist" (`MessageDoesNotExist = 2501` in the SDK's API constants).
    public static let doesNotExist: UInt32 = 2501
}

extension UserApiServiceError {
    /// Proton API error code. The SDK formats the API error info as `"<code>: <error> (<details>)"`
    /// (`ApiErrorInfo`'s Display in mail-api-shared), so the code is the leading number of the message.
    /// `0` when the message has no code.
    public var errorCode: UInt32 {
        let message: String
        switch self {
        case .badRequest(let text), .unauthorized(let text), .forbidden(let text), .notFound(let text),
            .unprocessableEntity(let text), .tooManyRequests(let text), .internalServerError(let text),
            .notImplemented(let text), .badGateway(let text), .serviceUnavailable(let text),
            .networkFailure(let text), .`internal`(let text):
            message = text
        case .otherHttpError(_, let text):
            message = text
        }
        let digits = message.prefix { $0.isNumber }
        return UInt32(digits) ?? 0
    }
}

extension ProtonError {
    /// Text for alerts and toasts. A plain property, not a `LocalizedError` conformance: InboxCore already
    /// conforms `ProtonError` to `Error`, and a second conformance would clash.
    public var errorDescription: String? {
        switch self {
        case .network:
            "No internet connection."
        case .serverError(let error):
            "Server error: \(error)"
        case .unexpected(let error):
            "Unexpected error: \(error)"
        case .otherReason(let reason):
            "\(reason)"
        case .nonProcessableActions:
            "This action couldn't be processed."
        }
    }
}
