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

import Dispatch
import InboxDesignSystem
import SwiftUI

/// Full-screen, transparent host for toasts. Put it in an overlay window or `.overlay`
/// and inject a `ToastStateStore` with `.environmentObject`.
public struct ToastSceneView: View {
    public typealias DispatchAfter = (DispatchTime, DispatchWorkItem) -> Void

    @EnvironmentObject private var toastStateStore: ToastStateStore
    @State private var dismissalWorkItems: [Toast: DispatchWorkItem] = [:]
    private let dispatchAfter: DispatchAfter

    public init(dispatchAfter: @escaping DispatchAfter) {
        self.dispatchAfter = dispatchAfter
    }

    public var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .bottom) {
                Color.clear
                ForEachEnumerated(toastStateStore.state.toasts, id: \.element) { toast, index in
                    ToastView(model: toast, didSwipeDown: { dismiss(toast: toast) })
                        .onGeometryChange(for: CGFloat.self, of: { geometry in geometry.size.height }) { height in
                            toastStateStore.state.toastHeights[toast] = height
                        }
                        .zIndex(Double(toastStateStore.state.toasts.count - index))
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                }
            }
            .padding(.bottom, extraBottomPadding(windowBottomInset: proxy.safeAreaInsets.bottom))
            .animation(.toastAnimation, value: toastStateStore.state.toasts)
            .animation(.toastAnimation, value: toastStateStore.state.bottomBar)
        }
        .onChange(of: toastStateStore.state.toasts, initial: true) { _, toasts in
            scheduleDismissals(for: Array(toasts))
        }
    }

    // MARK: - Private

    /// The tracked screen reports its bottom safe area (toolbar included). This view lives in its
    /// own window, which already respects the home indicator, so only the difference is added.
    private func extraBottomPadding(windowBottomInset: CGFloat) -> CGFloat {
        max(0, toastStateStore.state.bottomBar.effectiveHeight - windowBottomInset)
    }

    private func scheduleDismissals(for toasts: [Toast]) {
        for (toast, workItem) in dismissalWorkItems where !toasts.contains(toast) {
            workItem.cancel()
            dismissalWorkItems[toast] = nil
        }

        let store = toastStateStore
        for toast in toasts where dismissalWorkItems[toast] == nil && toast.duration > 0 {
            let workItem = DispatchWorkItem {
                MainActor.assumeIsolated {
                    store.dismiss(toast: toast)
                }
            }
            dismissalWorkItems[toast] = workItem
            dispatchAfter(.now() + toast.duration, workItem)
        }
    }

    private func dismiss(toast: Toast) {
        dismissalWorkItems[toast]?.cancel()
        dismissalWorkItems[toast] = nil
        toastStateStore.dismiss(toast: toast)
    }
}

extension View {
    /// Reports this view's bottom safe area (which includes a bottom toolbar) to the
    /// `ToastStateStore` in the environment, so toasts are shown above the toolbar.
    @MainActor
    public func trackBottomSafeAreaForToast() -> some View {
        modifier(TrackBottomSafeAreaForToastModifier())
    }
}

private struct TrackBottomSafeAreaForToastModifier: ViewModifier {
    @EnvironmentObject private var toastStateStore: ToastStateStore

    func body(content: Content) -> some View {
        content
            .onGeometryChange(for: CGFloat.self, of: { geometry in geometry.safeAreaInsets.bottom }) { bottomInset in
                toastStateStore.state.bottomBar.height = bottomInset
            }
            .onAppear {
                toastStateStore.state.bottomBar.isVisible = true
            }
            .onDisappear {
                toastStateStore.state.bottomBar.isVisible = false
            }
    }
}
