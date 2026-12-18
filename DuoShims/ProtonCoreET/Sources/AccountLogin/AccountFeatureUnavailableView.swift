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

import InboxDesignSystem
import SwiftUI

/// A full-screen notice for an account feature that needs one of Proton's private packages.
public struct AccountFeatureUnavailableView: View {
    private let title: String
    private let message: String

    public init(title: String, message: String) {
        self.title = title
        self.message = message
    }

    public var body: some View {
        VStack(spacing: DS.Spacing.large) {
            Image(systemName: "lock.slash")
                .font(.system(size: 40))
                .foregroundStyle(DS.Color.Text.weak)
                .accessibilityHidden(true)

            Text(verbatim: title)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundStyle(DS.Color.Text.norm)
                .multilineTextAlignment(.center)

            Text(verbatim: message)
                .font(.body)
                .foregroundStyle(DS.Color.Text.weak)
                .multilineTextAlignment(.center)
        }
        .padding(.horizontal, DS.Spacing.jumbo)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DS.Color.Background.norm)
    }
}

/// Shown by `AccountAuthCoordinator.accountView()` when nobody is signed in.
struct SignInUnavailableScreen: View {
    var body: some View {
        VStack(spacing: DS.Spacing.extraLarge) {
            Spacer()

            Image(DS.Images.mailProductLogo)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: 120, maxHeight: 96)
                .accessibilityHidden(true)

            Text(verbatim: "Proton Mail")
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(DS.Color.Text.norm)

            Text(verbatim: "Sign-in isn't available in this build: it needs Proton's private AccountLogin package.")
                .font(.body)
                .foregroundStyle(DS.Color.Text.weak)
                .multilineTextAlignment(.center)

            Spacer()
            Spacer()
        }
        .padding(.horizontal, DS.Spacing.jumbo)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(DS.Color.Background.norm)
    }
}
