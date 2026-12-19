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

import AccountLogin
import InboxDesignSystem
import SwiftUI

struct AccountAvatarButton: View {
    @ObservedObject var coordinator: AccountManagerCoordinator

    var body: some View {
        Button(action: { coordinator.requestSwitcher() }) {
            AccountInitialsAvatar(initials: coordinator.initials)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(verbatim: "Accounts"))
        .task {
            await coordinator.loadInitialsIfNeeded()
        }
    }
}

/// A circle in the brand color with the account initials, or a person icon when they aren't known.
struct AccountInitialsAvatar: View {
    let initials: String?

    var body: some View {
        ZStack {
            Circle()
                .fill(DS.Color.Brand.norm)

            if let initials {
                Text(verbatim: initials)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(DS.Color.Global.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.5)
                    .padding(2)
            } else {
                Image(systemName: "person.fill")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(DS.Color.Global.white)
            }
        }
        .frame(width: 28, height: 28)
    }
}

struct AccountManagerUnavailableSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            AccountFeatureUnavailableView(
                title: "Accounts",
                message: "Account management isn't available in this build: it needs Proton's private AccountManager package."
            )
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: { dismiss() }) {
                        Text(verbatim: "Close")
                    }
                }
            }
        }
        .presentationDetents([.medium])
    }
}

private struct AccountManagerSwitcherModifier: ViewModifier {
    @Binding var isPresented: Bool
    let coordinator: AccountManagerCoordinator

    func body(content: Content) -> some View {
        content
            .onReceive(coordinator.switcherRequests) { _ in
                isPresented = true
            }
            .sheet(isPresented: $isPresented) {
                AccountManagerUnavailableSheet()
            }
    }
}

private struct DuplicateAccountAlertModifier: ViewModifier {
    @Binding var isPresented: Bool
    let coordinator: AccountAuthCoordinator

    func body(content: Content) -> some View {
        content
            .alert(Text(verbatim: "This account is already signed in"), isPresented: $isPresented) {
                Button(action: { isPresented = false }) {
                    Text(verbatim: "OK")
                }
            }
    }
}

extension View {
    /// Presents the account switcher when the avatar from `AccountManagerCoordinator.avatarView()` is tapped.
    @MainActor
    public func withAccountManagerSwitcher(
        isPresented: Binding<Bool>,
        coordinator: AccountManagerCoordinator
    ) -> some View {
        modifier(AccountManagerSwitcherModifier(isPresented: isPresented, coordinator: coordinator))
    }

    /// Alert for signing in to an account that is already signed in. With sign-in unavailable it only
    /// shows if the caller sets `isPresented`.
    @MainActor
    public func withDuplicateAccountAlert(
        isPresented: Binding<Bool>,
        coordinator: AccountAuthCoordinator
    ) -> some View {
        modifier(DuplicateAccountAlertModifier(isPresented: isPresented, coordinator: coordinator))
    }
}
