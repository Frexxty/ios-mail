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

import SwiftUI
import proton_app_uniffi

/// Settings > "Sign in to another device with a QR code". The real screen scans a QR code shown on
/// another device and approves that sign-in, which needs Proton's private AccountLogin package.
public struct ScanQRCodeInstructionsView: View {
    private let viewModel: ScanQRCodeInstructionsViewModel

    public init(viewModel: ScanQRCodeInstructionsViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        AccountFeatureUnavailableView(
            title: "Sign in with a QR code",
            message: "Signing in on another device with a QR code isn't available in this build: it needs Proton's private AccountLogin package."
        )
    }
}

public final class ScanQRCodeInstructionsViewModel {
    public struct Dependencies {
        public let mailUserSession: MailUserSession
        public let productName: String

        public init(mailUserSession: MailUserSession, productName: String) {
            self.mailUserSession = mailUserSession
            self.productName = productName
        }
    }

    public let dependencies: Dependencies

    public init(dependencies: Dependencies) {
        self.dependencies = dependencies
    }
}
