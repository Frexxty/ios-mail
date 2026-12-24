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
import proton_app_uniffi

/// How the plans screen is shown: as a sheet with its own Close button, or pushed onto a navigation stack.
public enum PresentationMode: Equatable, Sendable {
    case modal
    case push
}

/// Stages of an App Store purchase made from the plans screen.
public enum TransactionProgress: Equatable, Sendable {
    case transactionInProgress
    case transactionCompleted
}

/// Stub view model for `AvailablePlansView`. This build can't load plans or buy anything, so
/// `transactionProgress` never emits.
@MainActor
public final class AvailablePlansViewModel: ObservableObject {
    public let appVersion: String
    public let presentationMode: PresentationMode
    public let transactionProgress: AnyPublisher<TransactionProgress, Never>

    public init(appVersion: String, presentationMode: PresentationMode, rustSession: MailUserSession) {
        self.appVersion = appVersion
        self.presentationMode = presentationMode
        self.transactionProgress = Empty<TransactionProgress, Never>(completeImmediately: false).eraseToAnyPublisher()
    }
}
