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
    import InboxCoreUI
    import InboxDesignSystem
    import SwiftUI
    import proton_app_uniffi

    /// Conversation screen of the demo mode, built from the real conversation components: collapsed message cells,
    /// `MessageDetailsView` (sender, recipients, reply/forward buttons) and the real top and bottom conversation
    /// toolbars. Only the message body is plain text, because real bodies are HTML rendered from the Rust SDK.
    struct DuoDemoConversationView: View {
        @Environment(\.dismiss) private var dismiss
        @Environment(\.closeConversationDetail) private var closeConversationDetail
        @State private var isStarred: Bool
        @State private var appearanceOverrideStore = MessageAppearanceOverrideStore()
        let conversation: DuoDemoConversation

        init(conversation: DuoDemoConversation) {
            self.conversation = conversation
            _isStarred = State(initialValue: conversation.isStarred)
        }

        var body: some View {
            ScrollView {
                VStack(alignment: .leading, spacing: DS.Spacing.mediumLight) {
                    Text(conversation.subject)
                        .font(.headline)
                        .fontWeight(.semibold)
                        .foregroundStyle(DS.Color.Text.norm)
                        .padding(.top, DS.Spacing.mediumLight)
                        .padding(.horizontal, DS.Spacing.large)

                    VStack(spacing: .zero) {
                        ForEach(Array(conversation.messages.dropLast().enumerated()), id: \.offset) { _, message in
                            CollapsedMessageCell(uiModel: collapsedModel(for: message), onTap: {})
                            Divider()
                        }
                        expandedLastMessage
                    }
                    .background(DS.Color.Background.norm)
                    .clipShape(RoundedRectangle(cornerRadius: DS.Radius.extraLarge))
                    .padding(.horizontal, DS.Spacing.standard)
                }
                .padding(.bottom, DS.Spacing.huge)
            }
            .background(DS.Color.Background.secondary)
            .navigationBarBackButtonHidden()
            .toolbar {
                if let closeConversationDetail {
                    ToolbarItemFactory.closeDetail(title: DuoL10n.closeConversation, action: closeConversationDetail)
                } else {
                    ToolbarItemFactory.back { dismiss() }
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .conversationTopToolbar(
                titleState: .init(
                    title: conversation.subject,
                    subtitle: conversation.messages.count > 1 ? "\(conversation.messages.count) messages" : nil
                ),
                trailingButton: {
                    Button(
                        isStarred ? L10n.Action.unstar : L10n.Action.star,
                        image: isStarred ? .starFilled : .star,
                        action: { isStarred.toggle() }
                    )
                    .tint(isStarred ? DS.Color.Star.selected : DS.Color.Icon.norm)
                }
            )
            .conversationBottomToolbar(
                actions: .conversation(
                    actions: AllConversationActions(
                        hiddenListActions: [],
                        visibleListActions: [
                            .markUnread,
                            .moveToSystemFolder(.init(localId: .init(value: 6), name: .archive)),
                            .moveToSystemFolder(.init(localId: .init(value: 3), name: .trash)),
                            .moveTo,
                            .labelAs,
                            .snooze,
                        ]
                    ),
                    conversationID: conversation.id
                ),
                mailbox: { .dummy },
                messageAppearanceOverrideStore: appearanceOverrideStore,
                editToolbarTapped: { _ in },
                messageActionSelected: { _ in },
                conversationActionSelected: { _ in }
            )
            .environment(\.messageAppearanceOverrideStore, appearanceOverrideStore)
        }

        private var expandedLastMessage: some View {
            let message = conversation.lastMessage
            return VStack(alignment: .leading, spacing: DS.Spacing.large) {
                MessageDetailsView(
                    isHeaderCollapsed: true,
                    uiModel: detailsModel(for: message),
                    trackers: .init(isSettingEnabled: true, info: .loaded(MessageDetailsPreviewProvider.testTrackers)),
                    mailbox: .dummy,
                    actionButtonsState: .enabled,
                    privacyLock: .loaded(.init(icon: .closedLock, color: .green, tooltip: .receiveE2e)),
                    onEvent: { _ in }
                )
                VStack(alignment: .leading, spacing: DS.Spacing.medium) {
                    ForEach(Array(message.paragraphs.enumerated()), id: \.offset) { _, paragraph in
                        Text(paragraph)
                            .font(.body)
                            .foregroundStyle(DS.Color.Text.norm)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .padding(.horizontal, DS.Spacing.large)
                .padding(.bottom, DS.Spacing.large)
                .textSelection(.enabled)
            }
        }

        private func collapsedModel(for message: DuoDemoConversation.Message) -> CollapsedMessageCellUIModel {
            .init(
                sender: message.senderName,
                date: message.date,
                recipients: [recipientMe],
                isRead: true,
                isDraft: false,
                isStarred: false,
                showPaperClip: false,
                avatar: avatar(for: message)
            )
        }

        private func detailsModel(for message: DuoDemoConversation.Message) -> MessageDetailsUIModel {
            .init(
                id: conversation.id,
                avatar: avatar(for: message),
                sender: .init(name: message.senderName, address: message.senderAddress),
                isSenderProtonOfficial: false,
                recipientsTo: [recipientMe],
                recipientsCc: [],
                recipientsBcc: [],
                date: message.date,
                location: nil,
                labels: conversation.labels,
                isStarred: isStarred,
                showPaperClip: !conversation.attachments.isEmpty
            )
        }

        private var recipientMe: MessageDetail.Recipient {
            .init(
                name: DuoDemoData.me.name,
                address: DuoDemoData.me.address,
                avatarInfo: .init(initials: "SU", color: .purple)
            )
        }

        private func avatar(for message: DuoDemoConversation.Message) -> AvatarUIModel {
            .init(
                info: .init(initials: message.initials, color: message.color),
                type: .sender(.init(params: .init(), blocked: .no))
            )
        }
    }
#endif
