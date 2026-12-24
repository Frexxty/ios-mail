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

public struct ToastView: View {
    let model: Toast
    let didSwipeDown: () -> Void

    public init(model: Toast, didSwipeDown: @escaping () -> Void) {
        self.model = model
        self.didSwipeDown = didSwipeDown
    }

    public var body: some View {
        VStack {
            if let button = model.button {
                switch button.type {
                case .largeBottom(let buttonTitle):
                    VStack(spacing: DS.Spacing.moderatelyLarge) {
                        textsView()
                        largeTitleButton(title: buttonTitle, action: button.action)
                    }
                case .smallTrailing(let content):
                    HStack(spacing: DS.Spacing.moderatelyLarge) {
                        textsView()
                        smallButton(content: content, action: button.action)
                    }
                }
            } else {
                textsView()
            }
        }
        .padding(.init(vertical: DS.Spacing.moderatelyLarge, horizontal: DS.Spacing.large))
        .background(model.style.color, in: RoundedRectangle(cornerRadius: DS.Radius.extraLarge))
        .safeAreaPadding(.horizontal, DS.Spacing.large)
        .safeAreaPadding(.bottom, DS.Spacing.large)
        .shadow(color: DS.Color.Global.black.opacity(model.shadowOpacity), radius: 20)
        .gesture(
            DragGesture(minimumDistance: 10, coordinateSpace: .local)
                .onEnded { value in
                    if value.translation.height > 0 {
                        didSwipeDown()
                    }
                }
        )
    }

    // MARK: - Private

    private var buttonBackgroundColor: Color {
        DS.Color.Background.norm.opacity(0.2)
    }

    private func textsView() -> some View {
        VStack(alignment: .leading, spacing: DS.Spacing.standard) {
            if let title = model.title {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.bold)
                    .foregroundStyle(DS.Color.Text.inverted)
                    .lineLimit(1)
            }
            Text(model.message)
                .font(.subheadline)
                .fontWeight(.regular)
                .foregroundStyle(DS.Color.Text.inverted)
                .lineLimit(7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    @ViewBuilder
    private func smallButton(content: Toast.ButtonType.ContentType, action: @escaping () async -> Void) -> some View {
        switch content {
        case .image(let imageResource):
            SwiftUI.Button(
                action: { Task { await action() } },
                label: {
                    Image(imageResource)
                        .padding(DS.Spacing.standard)
                        .foregroundStyle(DS.Color.Text.inverted)
                        .background(buttonBackgroundColor, in: Circle())
                }
            )
        case .title(let title):
            SwiftUI.Button(
                action: { Task { await action() } },
                label: {
                    Text(title)
                        .font(.footnote)
                        .fontWeight(.regular)
                        .foregroundStyle(DS.Color.Text.inverted)
                        .padding(.init(vertical: DS.Spacing.standard, horizontal: DS.Spacing.large))
                        .background(buttonBackgroundColor, in: Capsule())
                }
            )
        }
    }

    private func largeTitleButton(title: String, action: @escaping () async -> Void) -> some View {
        SwiftUI.Button(
            action: { Task { await action() } },
            label: {
                Text(title)
                    .font(.subheadline)
                    .fontWeight(.regular)
                    .foregroundStyle(DS.Color.Text.inverted)
                    .frame(maxWidth: .infinity)
                    .padding(.init(vertical: DS.Spacing.medium, horizontal: DS.Spacing.large))
                    .background(buttonBackgroundColor, in: Capsule())
            }
        )
    }
}

/// Sample toasts used by previews and snapshot tests.
public enum ToastViewPreviewProvider {
    public static var smallWarningShortTextNoAction: Toast {
        testToast(title: nil, message: "Short text with no action button", button: .none, style: .warning)
    }

    public static var smallErrorLongTextNoAction: Toast {
        testToast(title: nil, message: "Longer system message with the icon action button.", button: .none, style: .error)
    }

    public static var smallInformationLongTextWithButton: Toast {
        testToast(
            title: nil,
            message: "Longer system message with the icon action button.",
            button: .init(type: .smallTrailing(content: .image(DS.Icon.icArrowsRotate)), action: {}),
            style: .information
        )
    }

    public static var smallSuccessLongTextWithButton: Toast {
        testToast(
            title: nil,
            message: "Longer system message with the text action button.",
            button: .init(type: .smallTrailing(content: .title("Action")), action: {}),
            style: .success
        )
    }

    public static var bigErrorShortTextWithButton: Toast {
        testToast(
            title: "Oops!",
            message: "There was an issue while sending your email.",
            button: .init(type: .largeBottom(buttonTitle: "Action"), action: {}),
            style: .error
        )
    }

    public static var bigWarningShortTextWithButton: Toast {
        testToast(
            title: "Oops!",
            message: "There was an issue while sending your email.",
            button: .init(type: .largeBottom(buttonTitle: "Action"), action: {}),
            style: .warning
        )
    }

    public static var bigSuccessLongTextWithButton: Toast {
        testToast(
            title: "Hurray!",
            message: "It seems that there was no issue while sending your email. We apologize for the inconvenience. Our team is working diligently to resolve this problem.",
            button: .init(type: .largeBottom(buttonTitle: "Action"), action: {}),
            style: .success
        )
    }

    public static var bigErrorMaxLongTextWithButton: Toast {
        testToast(
            title: nil,
            message: String(repeating: "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. ", count: 10),
            button: .init(type: .largeBottom(buttonTitle: "Action"), action: {}),
            style: .error
        )
    }

    private static func testToast(title: String?, message: String, button: Toast.Button?, style: Toast.Style) -> Toast {
        .init(title: title, message: message, button: button, style: style, duration: Toast.Duration.custom(4))
    }
}
