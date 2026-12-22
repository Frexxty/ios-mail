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

/// Sign-in screen of this fork, shown when nobody is signed in. Proton's own screens are private; this is a plain
/// replacement that drives the public Rust SDK's login flow through `SignInModel`.
struct SignInScreen: View {
    private enum Field: Hashable {
        case username, password, twoFactorCode, mailboxPassword
    }

    @StateObject private var model: SignInModel
    @FocusState private var focusedField: Field?

    init(coordinator: AccountAuthCoordinator) {
        _model = StateObject(wrappedValue: SignInModel(coordinator: coordinator))
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DS.Spacing.extraLarge) {
                header
                fields
                if let errorMessage = model.errorMessage {
                    Text(verbatim: errorMessage)
                        .font(.subheadline)
                        .foregroundStyle(DS.Color.Notification.error)
                        .accessibilityIdentifier("signIn.error")
                }
                buttons
                Text(verbatim: "Unofficial build, not made or reviewed by Proton. Your password goes only to Proton's own sign-in code in the Rust SDK.")
                    .font(.footnote)
                    .foregroundStyle(DS.Color.Text.weak)
            }
            .padding(.horizontal, DS.Spacing.extraLarge)
            .padding(.vertical, DS.Spacing.jumbo)
            .frame(maxWidth: 440)
            .frame(maxWidth: .infinity)
        }
        .scrollDismissesKeyboard(.interactively)
        .background(DS.Color.Background.norm)
        .disabled(model.isBusy)
        .onChange(of: model.step) { _, step in
            focusedField =
                switch step {
                case .credentials: .username
                case .twoFactorCode: .twoFactorCode
                case .mailboxPassword: .mailboxPassword
                }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: DS.Spacing.small) {
            Text(verbatim: title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundStyle(DS.Color.Text.norm)
                .accessibilityAddTraits(.isHeader)
            Text(verbatim: subtitle)
                .font(.body)
                .foregroundStyle(DS.Color.Text.weak)
        }
    }

    private var title: String {
        switch model.step {
        case .credentials: "Sign in"
        case .twoFactorCode: "Two-factor code"
        case .mailboxPassword: "Mailbox password"
        }
    }

    private var subtitle: String {
        switch model.step {
        case .credentials: "Use your Proton account."
        case .twoFactorCode: "Enter the 6-digit code from your authenticator app, or a recovery code."
        case .mailboxPassword: "This account has a second password that unlocks the mailbox."
        }
    }

    @ViewBuilder
    private var fields: some View {
        switch model.step {
        case .credentials:
            VStack(spacing: DS.Spacing.large) {
                TextField(text: $model.username) { Text(verbatim: "Email or username") }
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .submitLabel(.next)
                    .focused($focusedField, equals: .username)
                    .onSubmit { focusedField = .password }
                    .signInField()
                    .accessibilityIdentifier("signIn.username")
                SecureField(text: $model.password) { Text(verbatim: "Password") }
                    .textContentType(.password)
                    .submitLabel(.go)
                    .focused($focusedField, equals: .password)
                    .onSubmit { model.submit() }
                    .signInField()
                    .accessibilityIdentifier("signIn.password")
            }
        case .twoFactorCode:
            TextField(text: $model.twoFactorCode) { Text(verbatim: "Code") }
                .textContentType(.oneTimeCode)
                .keyboardType(.asciiCapable)
                .focused($focusedField, equals: .twoFactorCode)
                .onSubmit { model.submit() }
                .signInField()
                .accessibilityIdentifier("signIn.code")
        case .mailboxPassword:
            SecureField(text: $model.mailboxPassword) { Text(verbatim: "Mailbox password") }
                .textContentType(.password)
                .submitLabel(.go)
                .focused($focusedField, equals: .mailboxPassword)
                .onSubmit { model.submit() }
                .signInField()
                .accessibilityIdentifier("signIn.mailboxPassword")
        }
    }

    private var buttons: some View {
        VStack(spacing: DS.Spacing.medium) {
            Button(action: { model.submit() }) {
                ZStack {
                    Text(verbatim: model.step == .credentials ? "Sign in" : "Continue")
                        .fontWeight(.semibold)
                        .opacity(model.isBusy ? 0 : 1)
                    if model.isBusy {
                        ProgressView()
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, DS.Spacing.small)
            }
            .buttonStyle(.borderedProminent)
            .tint(DS.Color.InteractionBrand.norm)
            .disabled(!model.canSubmit)
            .accessibilityIdentifier("signIn.submit")

            if model.step != .credentials {
                Button(action: { model.startOver() }) {
                    Text(verbatim: "Start over")
                        .frame(maxWidth: .infinity)
                }
                .tint(DS.Color.Text.weak)
            }
        }
    }
}

private extension View {
    func signInField() -> some View {
        self
            .textInputAutocapitalization(.never)
            .autocorrectionDisabled()
            .padding(DS.Spacing.large)
            .background(DS.Color.Background.secondary, in: RoundedRectangle(cornerRadius: DS.Radius.large))
    }
}
