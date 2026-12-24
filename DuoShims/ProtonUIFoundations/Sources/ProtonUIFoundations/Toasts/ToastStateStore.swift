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
import OrderedCollections

@MainActor
public final class ToastStateStore: ObservableObject {
    public struct State: Equatable {
        public var toasts: OrderedSet<Toast>
        public var toastHeights: [Toast: CGFloat]
        public var bottomBar: BottomBar

        public init(toasts: OrderedSet<Toast>, toastHeights: [Toast: CGFloat], bottomBar: BottomBar = BottomBar()) {
            self.toasts = toasts
            self.toastHeights = toastHeights
            self.bottomBar = bottomBar
        }

        /// Height of the tallest toast on screen, or zero when none is shown.
        public var maxToastHeight: CGFloat {
            toastHeights.values.max() ?? .zero
        }
    }

    @Published public var state: State

    public init(initialState: State) {
        self.state = initialState
    }

    public func present(toast: Toast) {
        state.toasts.append(toast)
    }

    public func dismiss(toast: Toast) {
        state.toasts.remove(toast)
        state.toastHeights[toast] = nil
    }

    public func dismiss(withID id: UUID) {
        let matching = state.toasts.filter { toast in toast.id == id }
        matching.forEach { toast in dismiss(toast: toast) }
    }
}

extension ToastStateStore.State {
    public static var initial: Self {
        .init(toasts: [], toastHeights: [:])
    }

    /// Bottom safe area (toolbar included) of the screen that toasts must stay above.
    /// Written by `View.trackBottomSafeAreaForToast()`.
    public struct BottomBar: Equatable, Sendable {
        public var height: CGFloat
        public var isVisible: Bool

        public init(height: CGFloat = 0, isVisible: Bool = false) {
            self.height = height
            self.isVisible = isVisible
        }

        public var effectiveHeight: CGFloat {
            isVisible ? height : .zero
        }
    }
}
