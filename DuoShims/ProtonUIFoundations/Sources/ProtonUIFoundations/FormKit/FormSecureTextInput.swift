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

struct FormSecureTextInput: View {
    private let configuration: SecureInput.Configuration
    @Binding private var text: String
    @State private var isSecureEntry: Bool = true

    init(configuration: SecureInput.Configuration, text: Binding<String>) {
        self.configuration = configuration
        self._text = text
    }

    var body: some View {
        HStack(spacing: DS.Spacing.mediumLight) {
            SecureInput(configuration: configuration, text: $text, isSecure: $isSecureEntry)
                .frame(height: 22)
            Button(action: { isSecureEntry.toggle() }) {
                Image(symbol: isSecureEntry ? .eye : .eyeSlash)
                    .foregroundStyle(DS.Color.Text.hint)
            }
        }
        .frame(maxWidth: .infinity)
    }
}
