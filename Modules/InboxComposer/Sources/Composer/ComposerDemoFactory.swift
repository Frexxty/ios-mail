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

#if DEBUG
    import SwiftUI

    /// Debug-only entry point used by the app's iPhone Duo demo mode (`-DuoDemo` launch argument) to show the real
    /// composer UI without a signed-in account. It's backed by `MockDraft`, the same in-memory draft the composer
    /// previews use, so nothing is saved or sent.
    public enum ComposerDemoFactory {
        @MainActor
        public static func makeComposer(
            sampleSubject: String,
            onDismiss: @escaping (ComposerDismissReason) -> Void
        ) -> some View {
            let draft = MockDraft.emptyMockDraft
            draft.mockSubject = sampleSubject
            return ComposerView(
                draft: draft,
                draftOrigin: .new,
                draftLastScheduledTime: nil,
                contactProvider: .mockInstance,
                isAddingAttachmentsEnabled: true,
                onDismiss: onDismiss
            )
        }
    }
#endif
