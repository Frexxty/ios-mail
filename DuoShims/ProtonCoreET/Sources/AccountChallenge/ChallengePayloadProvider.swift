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

/// Device info provider passed to `createMailSession(deviceInfoProvider:)`.
///
/// Proton's real provider collects device details (model, storage, keyboards, ...) for anti-abuse checks. This
/// build sends none: every field is empty, zero or false. Proton may ask for human verification more often.
public final class ChallengePayloadProvider: DeviceInfoProvider, @unchecked Sendable {
    public init() {}

    public func getDeviceInfo() async -> DeviceInfo {
        DeviceInfo(
            language: "",
            timezone: "",
            timezoneOffset: 0,
            model: "",
            brand: "",
            codename: "",
            uuid: "",
            country: "",
            rooted: false,
            fontScale: "",
            storage: 0,
            darkMode: false,
            keyboards: []
        )
    }
}
