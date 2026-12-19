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
    import InboxDesignSystem
    import SwiftUI
    import proton_app_uniffi

    /// Sample data for the iPhone Duo demo mode. Every person, address and company here is made up
    /// (addresses use the reserved example.com / example.org domains); none of it comes from a real mailbox.
    struct DuoDemoConversation: Identifiable, Hashable {
        struct Message: Hashable {
            let senderName: String
            let senderAddress: String
            let initials: String
            let color: Color
            let date: Date
            let paragraphs: [String]
        }

        let id: ID
        let subject: String
        let isRead: Bool
        let isStarred: Bool
        let labels: [LabelUIModel]
        let attachments: [AttachmentCapsuleUIModel]
        let messages: [Message]

        var lastMessage: Message { messages[messages.count - 1] }
    }

    enum DuoDemoData {
        static let me = (name: "Sample User", address: "sample.user@example.com")

        private static let now = Date(timeIntervalSince1970: 1_797_580_800)  // 2026-12-18 08:00 UTC

        private static func minutesAgo(_ minutes: Double) -> Date {
            now.addingTimeInterval(-minutes * 60)
        }

        static let workLabel = LabelUIModel(labelId: .init(value: 101), text: "Work", color: .green)
        static let travelLabel = LabelUIModel(labelId: .init(value: 102), text: "Travel", color: .orange)
        static let familyLabel = LabelUIModel(labelId: .init(value: 103), text: "Family", color: .pink)

        static let conversations: [DuoDemoConversation] = [
            .init(
                id: .init(value: 1),
                subject: "Foldable layout review: notes from today",
                isRead: false,
                isStarred: true,
                labels: [workLabel],
                attachments: [
                    AttachmentCapsuleUIModel(id: .init(value: 11), icon: DS.Icon.icFileTypeIconPdf, name: "layout-notes.pdf")
                ],
                messages: [
                    .init(
                        senderName: "Alex Example",
                        senderAddress: "alex@example.com",
                        initials: "AE",
                        color: .indigo,
                        date: minutesAgo(190),
                        paragraphs: ["Kicking off the thread for the foldable review. Agenda is in the PDF."]
                    ),
                    .init(
                        senderName: "Robin Placeholder",
                        senderAddress: "robin@example.org",
                        initials: "RP",
                        color: .teal,
                        date: minutesAgo(95),
                        paragraphs: ["Thanks Alex, I added the screenshots from the outer display."]
                    ),
                    .init(
                        senderName: "Alex Example",
                        senderAddress: "alex@example.com",
                        initials: "AE",
                        color: .indigo,
                        date: minutesAgo(12),
                        paragraphs: [
                            "Hi all,",
                            "Quick summary of today's review. When the phone is open we show folders, the message list and the conversation side by side. The actions for the open conversation sit in the vertical bar next to the camera.",
                            "When you fold it, the app keeps the conversation you were reading and goes back to the single-column layout.",
                            "Next step is checking the composer as a side sheet. Notes are attached.",
                            "Alex",
                        ]
                    ),
                ]
            ),
            .init(
                id: .init(value: 2),
                subject: "Your sample trip itinerary",
                isRead: false,
                isStarred: false,
                labels: [travelLabel],
                attachments: [
                    AttachmentCapsuleUIModel(id: .init(value: 21), icon: DS.Icon.icFileTypeIconPdf, name: "itinerary.pdf")
                ],
                messages: [
                    .init(
                        senderName: "Example Travel",
                        senderAddress: "trips@example.com",
                        initials: "ET",
                        color: .orange,
                        date: minutesAgo(48),
                        paragraphs: [
                            "Hello Sample User,",
                            "Here is the itinerary for your sample trip. This is demo content: no booking exists.",
                            "Day 1: arrive and check in. Day 2: walking tour. Day 3: fly home.",
                        ]
                    )
                ]
            ),
            .init(
                id: .init(value: 3),
                subject: "Weekend plans?",
                isRead: true,
                isStarred: false,
                labels: [familyLabel],
                attachments: [],
                messages: [
                    .init(
                        senderName: "Jamie Sample",
                        senderAddress: "jamie@example.org",
                        initials: "JS",
                        color: .pink,
                        date: minutesAgo(130),
                        paragraphs: ["Are we still on for Saturday? I can bring the board games."]
                    )
                ]
            ),
            .init(
                id: .init(value: 4),
                subject: "Invoice #0042 (sample)",
                isRead: true,
                isStarred: false,
                labels: [workLabel],
                attachments: [
                    AttachmentCapsuleUIModel(id: .init(value: 41), icon: DS.Icon.icFileTypeIconExcel, name: "invoice-0042.xls")
                ],
                messages: [
                    .init(
                        senderName: "Billing Example Co.",
                        senderAddress: "billing@example.com",
                        initials: "BE",
                        color: .blue,
                        date: minutesAgo(60 * 5),
                        paragraphs: ["Your sample invoice is attached. Nothing to pay: this is demo data."]
                    )
                ]
            ),
            .init(
                id: .init(value: 5),
                subject: "Design sync moved to Thursday",
                isRead: true,
                isStarred: true,
                labels: [workLabel],
                attachments: [],
                messages: [
                    .init(
                        senderName: "Morgan Testperson",
                        senderAddress: "morgan@example.com",
                        initials: "MT",
                        color: .green,
                        date: minutesAgo(60 * 9),
                        paragraphs: ["Heads up: the design sync moved to Thursday at 10:00."]
                    )
                ]
            ),
            .init(
                id: .init(value: 6),
                subject: "Photos from the sample hike",
                isRead: true,
                isStarred: false,
                labels: [familyLabel, travelLabel],
                attachments: [
                    AttachmentCapsuleUIModel(id: .init(value: 61), icon: DS.Icon.icFileTypeIconImage, name: "summit.jpg"),
                    AttachmentCapsuleUIModel(id: .init(value: 62), icon: DS.Icon.icFileTypeIconImage, name: "lake.jpg"),
                ],
                messages: [
                    .init(
                        senderName: "Jamie Sample",
                        senderAddress: "jamie@example.org",
                        initials: "JS",
                        color: .pink,
                        date: minutesAgo(60 * 26),
                        paragraphs: ["Two favourites from the hike, more in the shared album."]
                    )
                ]
            ),
            .init(
                id: .init(value: 7),
                subject: "Welcome to the demo inbox",
                isRead: true,
                isStarred: false,
                labels: [],
                attachments: [],
                messages: [
                    .init(
                        senderName: "Demo Mode",
                        senderAddress: "demo@example.com",
                        initials: "DM",
                        color: .purple,
                        date: minutesAgo(60 * 50),
                        paragraphs: [
                            "This build runs in demo mode (-DuoDemo launch argument, Debug builds only).",
                            "It shows the real mailbox, sidebar and conversation screens filled with sample data, because signing in needs Proton's private login package.",
                        ]
                    )
                ]
            ),
        ]
        + (8...16).map { index in
            DuoDemoConversation(
                id: .init(value: UInt64(index)),
                subject: "Sample newsletter #\(index - 7)",
                isRead: true,
                isStarred: false,
                labels: [],
                attachments: [],
                messages: [
                    .init(
                        senderName: "Example Newsletter",
                        senderAddress: "news@example.com",
                        initials: "EN",
                        color: .gray,
                        date: minutesAgo(Double(60 * 24 * index)),
                        paragraphs: ["Sample newsletter body \(index - 7)."]
                    )
                ]
            )
        }

        static func cellModel(for conversation: DuoDemoConversation, isSelected: Bool) -> MailboxItemCellUIModel {
            let last = conversation.lastMessage
            var senders: [String] = []
            for message in conversation.messages where !senders.contains(message.senderName) {
                senders.append(message.senderName)
            }
            return MailboxItemCellUIModel(
                id: conversation.id,
                conversationID: conversation.id,
                type: .conversation,
                avatar: AvatarUIModel(
                    info: AvatarInfo(initials: last.initials, color: last.color),
                    type: .sender(.init(params: .init(), blocked: .no))
                ),
                emails: senders.joined(separator: ", "),
                subject: conversation.subject,
                date: last.date,
                location: nil,
                locationIcon: nil,
                isRead: conversation.isRead,
                isStarred: conversation.isStarred,
                isSelected: isSelected,
                isSenderProtonOfficial: false,
                messagesCount: conversation.messages.count > 1 ? UInt64(conversation.messages.count) : 0,
                labelUIModel: .init(labelModels: conversation.labels),
                attachments: .init(
                    previewables: conversation.attachments,
                    containsCalendarInvitation: false,
                    totalCount: conversation.attachments.count
                ),
                expirationDate: nil,
                snoozeDate: nil,
                isDraftMessage: false,
                shouldUseSnoozedColorForDate: false
            )
        }

        // MARK: - Sidebar

        static let systemLabels: [PMSystemLabel] = [
            systemLabel(id: 1, .inbox, "Inbox", order: 1, count: 2),
            systemLabel(id: 2, .drafts, "Drafts", order: 2),
            systemLabel(id: 3, .sent, "Sent", order: 3),
            systemLabel(id: 4, .starred, "Starred", order: 4),
            systemLabel(id: 5, .archive, "Archive", order: 5),
            systemLabel(id: 6, .spam, "Spam", order: 6),
            systemLabel(id: 7, .trash, "Trash", order: 7),
            systemLabel(id: 8, .allMail, "All mail", order: 8),
        ]

        static let customFolders: [PMCustomFolder] = [
            folder(id: 201, "Projects", color: "#8080FF", unread: 1),
            folder(id: 202, "Receipts", color: "#1DA583"),
        ]

        static let customLabels: [PMCustomLabel] = [
            label(id: 101, "Work", color: "#1DA583"),
            label(id: 102, "Travel", color: "#F78400"),
            label(id: 103, "Family", color: "#EC3E7C"),
        ]

        private static func systemLabel(id: UInt64, _ systemLabel: SystemLabel, _ name: String, order: UInt32, count: UInt64 = 0) -> PMSystemLabel {
            .init(
                id: .init(value: id),
                display: true,
                description: .system(systemLabel),
                name: name,
                notify: false,
                displayOrder: order,
                sticky: false,
                count: count
            )
        }

        private static func folder(id: UInt64, _ name: String, color: String, unread: UInt64 = 0) -> PMCustomFolder {
            .init(
                id: .init(value: id),
                parentId: nil,
                children: [],
                color: .init(value: color),
                description: .folder,
                display: true,
                expanded: true,
                name: name,
                notify: false,
                displayOrder: UInt32(id),
                path: nil,
                sticky: false,
                total: 0,
                unread: unread
            )
        }

        private static func label(id: UInt64, _ name: String, color: String) -> PMCustomLabel {
            .init(
                id: .init(value: id),
                color: .init(value: color),
                description: .label,
                display: true,
                name: name,
                notify: false,
                displayOrder: UInt32(id),
                sticky: false,
                total: 0,
                unread: 0
            )
        }
    }

    /// Feeds the real `SidebarModel` with the sample folders and labels above.
    final class DuoDemoSidebar: SidebarProtocol, @unchecked Sendable {
        func allCustomFolders() async -> SidebarAllCustomFoldersResult {
            .ok(DuoDemoData.customFolders)
        }

        func collapseFolder(localId: ID) async -> VoidActionResult {
            .ok
        }

        func customFolders() async -> SidebarCustomFoldersResult {
            .ok(DuoDemoData.customFolders)
        }

        func expandFolder(localId: ID) async -> VoidActionResult {
            .ok
        }

        func customLabels() async -> SidebarCustomLabelsResult {
            .ok(DuoDemoData.customLabels)
        }

        func systemLabels() async -> SidebarSystemLabelsResult {
            .ok(DuoDemoData.systemLabels)
        }

        func watchLabels(callback: LiveQueryCallback) async -> SidebarWatchLabelsResult {
            .ok(DuoDemoWatchHandle(noPointer: .init()))
        }
    }

    /// `WatchHandle` without a Rust object behind it (there is no session in demo mode).
    final class DuoDemoWatchHandle: WatchHandle, @unchecked Sendable {
        override func disconnect() {
            // Nothing to disconnect; calling super would dereference a nil pointer.
        }
    }
#endif
