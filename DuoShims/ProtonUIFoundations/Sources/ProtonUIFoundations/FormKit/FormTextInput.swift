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

/// A titled text input on a rounded card, with validation and an optional footer.
public struct FormTextInput: View {
    public enum InputType {
        case secureOneline(SecureInput.Configuration)
        case multiline
    }

    public enum ValidationStatus: Equatable, Sendable {
        case ok
        case failure(String)

        public var isFailure: Bool {
            switch self {
            case .ok:
                false
            case .failure:
                true
            }
        }

        public var isSuccess: Bool {
            !isFailure
        }
    }

    private let title: LocalizedStringResource
    private let placeholder: LocalizedStringResource?
    private let footer: LocalizedStringResource?
    private let inputType: InputType
    @Binding private var text: String
    @Binding private var validation: ValidationStatus
    @FocusState private var isFocused: Bool

    public init(
        title: LocalizedStringResource,
        placeholder: LocalizedStringResource? = nil,
        footer: LocalizedStringResource? = nil,
        text: Binding<String>,
        validation: Binding<ValidationStatus>,
        inputType: InputType
    ) {
        self.title = title
        self.placeholder = placeholder
        self.footer = footer
        self._text = text
        self._validation = validation
        self.inputType = inputType
    }

    public var body: some View {
        VStack(spacing: DS.Spacing.standard) {
            VStack(alignment: .leading, spacing: DS.Spacing.compact) {
                Text(title)
                    .font(.subheadline)
                    .foregroundStyle(titleColor)
                    .animation(.easeOut(duration: 0.2), value: isFocused)
                input()
            }
            .padding(.all, DS.Spacing.large)
            .frame(maxWidth: .infinity, minHeight: minimalContainerHeight, alignment: .topLeading)
            .background(DS.Color.BackgroundInverted.secondary)
            .clipShape(RoundedRectangle(cornerRadius: DS.Radius.extraLarge))
            .overlay(
                RoundedRectangle(cornerRadius: DS.Radius.extraLarge)
                    .stroke(validation.isFailure ? DS.Color.Notification.error : Color.clear, lineWidth: 1)
            )

            if case .failure(let description) = validation {
                Text(description)
                    .font(.footnote)
                    .foregroundStyle(DS.Color.Notification.error)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, DS.Spacing.large)
                    .transition(.move(edge: .top).combined(with: .opacity))
            } else if let footer {
                FormFootnoteText(footer)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, DS.Spacing.large)
            }
        }
        .animation(.easeInOut(duration: 0.2), value: validation)
    }

    // MARK: - Private

    private var titleColor: Color {
        if validation.isFailure {
            return DS.Color.Notification.error
        }
        return isFocused ? DS.Color.Text.accent : DS.Color.Text.weak
    }

    private var minimalContainerHeight: CGFloat {
        switch inputType {
        case .secureOneline:
            80
        case .multiline:
            150
        }
    }

    @ViewBuilder
    private func input() -> some View {
        switch inputType {
        case .secureOneline(let configuration):
            FormSecureTextInput(configuration: configuration, text: $text)
                .focused($isFocused)
        case .multiline:
            ZStack(alignment: .topLeading) {
                TextEditor(text: $text)
                    .scrollContentBackground(.hidden)
                    .focused($isFocused)
                    .padding(.top, -DS.Spacing.standard)
                    .padding(.leading, -DS.Spacing.small)
                    .tint(DS.Color.Text.accent)
                if text.isEmpty, let placeholder {
                    Text(placeholder)
                        .foregroundStyle(DS.Color.Text.hint)
                        .allowsHitTesting(false)
                }
            }
        }
    }
}

extension Binding where Value == FormTextInput.ValidationStatus {
    /// A binding that always reports `.ok`, for inputs without validation.
    public static var noValidation: Self {
        .readonly { .ok }
    }
}
