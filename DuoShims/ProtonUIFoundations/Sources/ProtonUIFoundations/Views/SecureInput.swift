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
import UIKit

/// A `UITextField` wrapper whose secure-entry mode can be toggled and whose input can be
/// limited to a character set (for PIN entry).
public struct SecureInput: UIViewRepresentable {
    public struct Configuration {
        public let font: UIFont?
        public let alignment: NSTextAlignment
        public let placeholder: LocalizedStringResource?
        public let keyboardType: UIKeyboardType
        public let allowedCharacters: CharacterSet?

        public init(
            font: UIFont?,
            alignment: NSTextAlignment,
            placeholder: LocalizedStringResource?,
            keyboardType: UIKeyboardType,
            allowedCharacters: CharacterSet?
        ) {
            self.font = font
            self.alignment = alignment
            self.placeholder = placeholder
            self.keyboardType = keyboardType
            self.allowedCharacters = allowedCharacters
        }
    }

    let configuration: Configuration
    @Binding var text: String
    @Binding var isSecure: Bool

    public init(configuration: Configuration, text: Binding<String>, isSecure: Binding<Bool>) {
        self.configuration = configuration
        self._text = text
        self._isSecure = isSecure
    }

    public func makeUIView(context: Context) -> UITextField {
        let textField = UITextField()
        textField.delegate = context.coordinator
        textField.textAlignment = configuration.alignment
        textField.font = configuration.font ?? UIFont.preferredFont(forTextStyle: .body)
        textField.adjustsFontForContentSizeCategory = true
        textField.placeholder = configuration.placeholder?.string
        textField.isSecureTextEntry = isSecure
        textField.autocorrectionType = .no
        textField.autocapitalizationType = .none
        textField.spellCheckingType = .no
        textField.borderStyle = .none
        textField.keyboardType = configuration.keyboardType
        textField.textColor = UIColor(DS.Color.Text.norm)
        textField.tintColor = UIColor(DS.Color.Text.accent)
        textField.setContentHuggingPriority(.defaultLow, for: .horizontal)
        textField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        textField.addTarget(context.coordinator, action: #selector(Coordinator.textChanged(_:)), for: .editingChanged)
        return textField
    }

    public func updateUIView(_ uiView: UITextField, context: Context) {
        context.coordinator.parent = self
        if uiView.text != text {
            uiView.text = text
        }
        if uiView.isSecureTextEntry != isSecure {
            uiView.isSecureTextEntry = isSecure
        }
    }

    public func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    public final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: SecureInput

        init(_ parent: SecureInput) {
            self.parent = parent
        }

        @objc func textChanged(_ sender: UITextField) {
            parent.text = sender.text ?? ""
        }

        public func textField(
            _ textField: UITextField,
            shouldChangeCharactersIn range: NSRange,
            replacementString string: String
        ) -> Bool {
            guard !string.isEmpty, let allowedCharacters = parent.configuration.allowedCharacters else {
                return true
            }
            return allowedCharacters.isSuperset(of: CharacterSet(charactersIn: string))
        }
    }
}
