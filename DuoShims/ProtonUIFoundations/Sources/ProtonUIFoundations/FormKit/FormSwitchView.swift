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

public struct FormSwitchView: View {
    private let title: LocalizedStringResource
    @Binding private var isOn: Bool

    public init(title: LocalizedStringResource, isOn: Binding<Bool>) {
        self.title = title
        self._isOn = isOn
    }

    public var body: some View {
        HStack {
            Text(title)
                .foregroundStyle(DS.Color.Text.norm)
            Spacer(minLength: DS.Spacing.standard)
            Toggle(String.empty, isOn: $isOn)
                .labelsHidden()
                .tint(DS.Color.Text.accent)
        }
        .padding(.horizontal, DS.Spacing.large)
        .padding(.vertical, DS.Spacing.mediumLight)
        .frame(maxWidth: .infinity)
        .background(DS.Color.BackgroundInverted.secondary)
        .clipShape(RoundedRectangle(cornerRadius: DS.Radius.extraLarge))
    }
}
