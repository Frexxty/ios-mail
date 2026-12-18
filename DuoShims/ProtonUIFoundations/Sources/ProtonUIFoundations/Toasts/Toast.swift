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

import Foundation
import InboxDesignSystem
import SwiftUI

/// A transient message shown at the bottom of the screen by `ToastSceneView`.
///
/// Equality and hashing ignore `id`, so presenting the same toast twice shows it once.
public struct Toast: Hashable, @unchecked Sendable {
    public let id: UUID
    public let title: String?
    public let message: String
    public let button: Button?
    public let style: Style
    public let duration: TimeInterval

    public enum Duration: Hashable, Sendable {
        /// Duration with a custom interval.
        case custom(TimeInterval)
        /// 1.5 s
        case short
        /// 3 s
        case medium
        /// 8 s
        case long

        public var timeInterval: TimeInterval {
            switch self {
            case .custom(let interval):
                interval
            case .short:
                1.5
            case .medium:
                3.0
            case .long:
                8.0
            }
        }
    }

    public init(
        id: UUID = UUID(),
        title: String?,
        message: String,
        button: Button?,
        style: Style,
        duration: Duration
    ) {
        self.init(id: id, title: title, message: message, button: button, style: style, duration: duration.timeInterval)
    }

    init(
        id: UUID = UUID(),
        title: String?,
        message: String,
        button: Button?,
        style: Style,
        duration: TimeInterval
    ) {
        self.id = id
        self.title = title
        self.message = message
        self.button = button
        self.style = style
        self.duration = duration
    }

    public static func == (lhs: Toast, rhs: Toast) -> Bool {
        lhs.title == rhs.title
            && lhs.message == rhs.message
            && lhs.button == rhs.button
            && lhs.style == rhs.style
            && lhs.duration == rhs.duration
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(title)
        hasher.combine(message)
        hasher.combine(button)
        hasher.combine(style)
        hasher.combine(duration)
    }

    public struct Button: Hashable, @unchecked Sendable {
        public let type: ButtonType
        public let action: () async -> Void

        public init(type: ButtonType, action: @escaping () async -> Void) {
            self.type = type
            self.action = action
        }

        public static func == (lhs: Toast.Button, rhs: Toast.Button) -> Bool {
            lhs.type == rhs.type
        }

        public func hash(into hasher: inout Hasher) {
            hasher.combine(type)
        }
    }

    public enum Style: Hashable, Sendable {
        case error
        case information
        case success
        case warning
    }

    public enum ButtonType: Hashable, Sendable {
        case largeBottom(buttonTitle: String)
        case smallTrailing(content: ContentType)

        public enum ContentType: Hashable, Sendable {
            case image(ImageResource)
            case title(String)
        }
    }
}

extension Toast {
    public static var comingSoon: Self {
        .information(message: "Coming soon")
    }

    public static func error(message: String, duration: Toast.Duration = .short) -> Self {
        .noButton(message: message, style: .error, duration: duration)
    }

    public static func information(message: String, duration: Toast.Duration = .short) -> Self {
        .noButton(message: message, style: .information, duration: duration)
    }

    var shadowOpacity: CGFloat {
        let smallToastOpacity: CGFloat = 0.4
        let bigToastOpacity: CGFloat = 0.2

        guard let button else {
            return smallToastOpacity
        }

        switch button.type {
        case .smallTrailing:
            return smallToastOpacity
        case .largeBottom:
            return bigToastOpacity
        }
    }

    private static func noButton(message: String, style: Toast.Style, duration: Toast.Duration) -> Self {
        .init(title: .none, message: message, button: .none, style: style, duration: duration)
    }
}

extension Toast.Style {
    var color: Color {
        switch self {
        case .error:
            DS.Color.Notification.error
        case .information:
            DS.Color.Notification.norm
        case .success:
            DS.Color.Notification.success
        case .warning:
            DS.Color.Notification.warning
        }
    }
}
