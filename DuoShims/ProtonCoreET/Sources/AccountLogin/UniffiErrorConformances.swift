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

import proton_app_uniffi

// The Rust SDK's uniffi bindings generate these result error enums as plain enums, but the app throws them
// (`throws(UserSessionError)` in the Sourcery-generated `Rust.generated.swift` files) and wraps them in
// `Result`. Upstream the conformances come from Proton's private et-protoncore package, which every module
// that needs them reaches through AccountLogin. ProtonError and AttachmentDataError are conformed in
// InboxCore, and the uniffi-generated errors (PasswordError, SignupError, ...) already conform, so they are
// left out here to avoid duplicate conformances.
extension ActionError: @retroactive Error {}
extension AddGroupRecipientError: @retroactive Error {}
extension AddSingleRecipientError: @retroactive Error {}
extension DraftAddressValidationError: @retroactive Error {}
extension DraftAttachmentDispositionSwapError: @retroactive Error {}
extension DraftAttachmentError: @retroactive Error {}
extension DraftAttachmentRetryError: @retroactive Error {}
extension DraftAttachmentUploadError: @retroactive Error {}
extension DraftCancelScheduleSendError: @retroactive Error {}
extension DraftDiscardError: @retroactive Error {}
extension DraftExpirationError: @retroactive Error {}
extension DraftOpenError: @retroactive Error {}
extension DraftPasswordError: @retroactive Error {}
extension DraftSaveError: @retroactive Error {}
extension DraftSenderAddressChangeError: @retroactive Error {}
extension DraftSendError: @retroactive Error {}
extension DraftUndoSendError: @retroactive Error {}
extension EventError: @retroactive Error {}
extension LoginError: @retroactive Error {}
extension MailScrollerError: @retroactive Error {}
extension PinAuthError: @retroactive Error {}
extension PinSetError: @retroactive Error {}
extension PostLoginValidationError: @retroactive Error {}
extension ProcessTargetDeviceQrError: @retroactive Error {}
extension RemoveRecipientError: @retroactive Error {}
extension SnoozeError: @retroactive Error {}
extension UnexpectedError: @retroactive Error {}
extension UserApiServiceError: @retroactive Error {}
extension UserSessionError: @retroactive Error {}
