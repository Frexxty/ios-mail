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

import InboxSnapshotTesting
import ProtonUIFoundations
import SnapshotTesting
import SwiftUI
import Testing

@testable import ProtonMail

/// Regular width (iPhone Duo inner display, iPad) shows sidebar | list | conversation; compact width keeps the
/// phone layout. Uses the Debug demo root, which renders the real layout code with sample data.
@MainActor
struct MailSplitLayoutSnapshotTests {
    @Test
    func regularWidthShowsThreeColumns() {
        assertSnapshots(
            matching: UIHostingController(rootView: demoRoot),
            on: [("iPadPro11_landscape", .iPadPro11(.landscape))],
            styles: [.light]
        )
    }

    @Test
    func compactWidthKeepsPhoneLayout() {
        assertSnapshots(
            matching: UIHostingController(rootView: demoRoot),
            on: [("iPhoneX", .iPhoneX)],
            styles: [.light]
        )
    }

    @Test
    func emptyDetailColumn() {
        assertSnapshotsOnIPhoneX(of: MailDetailEmptyView())
    }

    private var demoRoot: some View {
        DuoDemoRootView()
            .environmentObject(AppUIStateStore())
            .environmentObject(ToastStateStore(initialState: .initial))
            .environmentObject(RefreshToolbarNotifier())
    }
}
