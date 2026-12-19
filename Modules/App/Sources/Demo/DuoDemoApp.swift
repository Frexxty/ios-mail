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
    import InboxAttribution
    import InboxComposer
    import InboxCoreUI
    import InboxDesignSystem
    import InboxIAP
    import ProtonUIFoundations
    import SwiftUI
    import proton_app_uniffi

    /// iPhone Duo showcase, Debug builds only. Start the app with the `-DuoDemo` launch argument.
    ///
    /// Signing in needs Proton's private AccountLogin package, which this fork can't build, so this mode renders
    /// the app's real UI components (sidebar, mailbox list and cells, message header, toolbars, composer and the
    /// `MailSplitView` layout) with the sample data from `DuoDemoData`. No Rust session is created.
    ///
    /// Deep links drive it from scripts (`xcrun simctl openurl <device> <url>`):
    /// - `protonmail://duo-demo/open/<conversation id>` opens a conversation
    /// - `protonmail://duo-demo/close` closes it
    /// - `protonmail://duo-demo/compose` opens the composer
    /// - `protonmail://duo-demo/select` starts selection mode
    /// Flags take a value (`-DuoDemo YES`) so UserDefaults parses the arguments after them. With
    /// `-DuoDemoPhoneLayout YES` the split layout is disabled ("before" screenshots: phone UI on the inner display).
    struct DuoDemoApp: App {
        static var isRequested: Bool {
            CommandLine.arguments.contains("-DuoDemo")
        }

        static var forcesPhoneLayout: Bool {
            CommandLine.arguments.contains("-DuoDemoPhoneLayout")
        }

        private let appUIStateStore = AppUIStateStore()
        private let toastStateStore = ToastStateStore(initialState: .initial)
        private let refreshToolbarNotifier = RefreshToolbarNotifier()

        var body: some Scene {
            WindowGroup {
                DuoDemoRootView()
                    .environmentObject(appUIStateStore)
                    .environmentObject(toastStateStore)
                    .environmentObject(refreshToolbarNotifier)
            }
        }
    }

    @MainActor
    final class DuoDemoStore: ObservableObject {
        @Published private(set) var layout: MailLayout = .stack
        @Published var path: [ID] = []
        @Published private(set) var openedConversationID: ID?
        @Published var isComposerPresented = false
        @Published var isUnreadFilterOn = false
        @Published var columnVisibility: NavigationSplitViewVisibility = .all

        let selectionState = SelectionModeState()
        let selectionModifier: SelectionModeStateModifier
        let scrollAnchor = ListScrollAnchor<ID>()
        let loadingBarPresenter = LoadingBarPresenter()
        let dataSource = PaginatedListDataSource<MailboxItemCellUIModel>(fetchMore: { _ in })
        let sidebarModel = SidebarModel(
            state: .initial,
            sidebar: DuoDemoSidebar(),
            upsellEligibilityPublisher: .init(constant: .notEligible)
        )

        init() {
            selectionModifier = SelectionModeStateModifier(state: selectionState)
            reloadList()
            applyLaunchArguments()
        }

        /// Screenshot scripts set the initial state with launch arguments: `simctl openurl` shows an
        /// "Open in Proton Mail?" prompt for custom URL schemes, so deep links can't be used unattended.
        /// `-DuoDemoOpen <id>` opens a conversation, `-DuoDemoCompose YES` the composer,
        /// `-DuoDemoSelect YES` selection mode.
        private func applyLaunchArguments() {
            let defaults = UserDefaults.standard
            let conversationID = defaults.integer(forKey: "DuoDemoOpen")
            if conversationID > 0 {
                open(ID(value: UInt64(conversationID)))
            }
            if defaults.bool(forKey: "DuoDemoSelect") {
                startSelection()
            }
            if defaults.bool(forKey: "DuoDemoCompose") {
                isComposerPresented = true
            }
        }

        var openedConversation: DuoDemoConversation? {
            openedConversationID.flatMap(conversation(id:))
        }

        func conversation(id: ID) -> DuoDemoConversation? {
            DuoDemoData.conversations.first { $0.id == id }
        }

        func open(_ id: ID) {
            openedConversationID = id
            if layout == .stack {
                path = [id]
            }
            reloadList()
        }

        func closeDetail() {
            openedConversationID = nil
            if layout == .stack {
                path = []
            }
            reloadList()
        }

        /// Same rule as `MailboxModel.updateLayout`: the open conversation moves between the stack and the
        /// detail column, so folding or unfolding keeps it.
        func updateLayout(_ newLayout: MailLayout) {
            let newLayout = DuoDemoApp.forcesPhoneLayout ? .stack : newLayout
            guard newLayout != layout else { return }
            layout = newLayout
            path = newLayout == .stack ? openedConversationID.map { [$0] } ?? [] : []
        }

        func pathChanged(_ newPath: [ID]) {
            if layout == .stack, newPath.isEmpty, openedConversationID != nil {
                openedConversationID = nil
                reloadList()
            }
        }

        func toggleUnreadFilter() {
            isUnreadFilterOn.toggle()
            reloadList()
        }

        func startSelection() {
            let items = DuoDemoData.conversations.prefix(2).map {
                DuoDemoData.cellModel(for: $0, isSelected: true).toSelectedItem()
            }
            for item in items {
                _ = selectionModifier.addMailboxItem(item)
            }
            reloadList()
        }

        var unreadCount: UInt64 {
            UInt64(DuoDemoData.conversations.filter { !$0.isRead }.count)
        }

        private func reloadList() {
            let conversations = DuoDemoData.conversations.filter { !isUnreadFilterOn || !$0.isRead }
            let items = conversations.map { conversation in
                // In the split layout the open conversation is highlighted in the list, like a selected row.
                DuoDemoData.cellModel(
                    for: conversation,
                    isSelected: (layout == .split && conversation.id == openedConversationID)
                        || selectionState.selectedItems.contains { $0.id == conversation.id }
                )
            }
            dataSource.fetchInitialPage()
            dataSource.handle(update: .init(isLastPage: true, value: .append(items: items)))
        }
    }

    struct DuoDemoRootView: View {
        @Environment(\.horizontalSizeClass) private var horizontalSizeClass
        @EnvironmentObject private var appUIStateStore: AppUIStateStore
        @EnvironmentObject private var toastStateStore: ToastStateStore
        @StateObject private var store = DuoDemoStore()
        @StateObject private var upsellCoordinator = UpsellCoordinator(
            mailUserSession: .dummy,
            userAttributionService: UserAttributionService(isFeatureEnabled: { false }, userDefaults: .standard),
            configuration: .mail
        )

        var body: some View {
            ZStack {
                layoutBody
                if store.layout == .stack {
                    SidebarScreen(screenModel: store.sidebarModel) { _ in }
                        .zIndex(appUIStateStore.sidebarState.zIndex)
                }
            }
            .adaptivePresentation(isPresented: $store.isComposerPresented) {
                ComposerDemoFactory.makeComposer(sampleSubject: "Sample: notes for the foldable review") { _ in
                    store.isComposerPresented = false
                }
                .environmentObject(toastStateStore)
            }
            .onChange(of: horizontalSizeClass, initial: true) { _, sizeClass in
                store.updateLayout(MailLayout(horizontalSizeClass: sizeClass))
            }
            .onChange(of: store.path) { _, newPath in
                store.pathChanged(newPath)
            }
            .onOpenURL(perform: handleDeepLink)
            .environmentObject(upsellCoordinator)
            .environmentObject(store.loadingBarPresenter)
            .environment(\.upsellEligibility, .notEligible)
            .environment(\.mailLayout, store.layout)
            .detectsVerticalToolbar()
        }

        @ViewBuilder
        private var layoutBody: some View {
            switch store.layout {
            case .stack:
                NavigationStack(path: $store.path) {
                    DuoDemoMailboxColumn(store: store)
                        .navigationDestination(for: ID.self) { id in
                            if let conversation = store.conversation(id: id) {
                                DuoDemoConversationView(conversation: conversation)
                            }
                        }
                }
            case .split:
                MailSplitView(columnVisibility: $store.columnVisibility, hasDetail: store.openedConversationID != nil) {
                    SidebarScreen(screenModel: store.sidebarModel, presentation: .column) { _ in }
                } content: {
                    DuoDemoMailboxColumn(store: store)
                } detail: {
                    splitDetail
                }
            }
        }

        @ViewBuilder
        private var splitDetail: some View {
            Group {
                if let conversation = store.openedConversation {
                    DuoDemoConversationView(conversation: conversation)
                        .id(conversation.id)
                } else {
                    MailDetailEmptyView()
                }
            }
            .toolbar {
                MailboxComposeToolbarItem(prefersPinnedPlacement: true) {
                    store.isComposerPresented = true
                }
            }
            .environment(\.closeConversationDetail, store.closeDetail)
        }

        private func handleDeepLink(_ url: URL) {
            guard url.host() == "duo-demo" else { return }
            let parts = url.pathComponents.filter { $0 != "/" }
            switch parts.first {
            case "open":
                if let rawID = parts.dropFirst().first, let value = UInt64(rawID) {
                    store.open(ID(value: value))
                }
            case "close":
                store.closeDetail()
            case "compose":
                store.isComposerPresented = true
            case "select":
                store.startSelection()
            case "sidebar":
                appUIStateStore.toggleSidebar(isOpen: true)
            default:
                break
            }
        }
    }

    /// Mailbox list column: the real `MailboxItemsListView` (cells, swipe actions, list styling) and the real
    /// mailbox toolbars, fed with sample conversations.
    private struct DuoDemoMailboxColumn: View {
        @EnvironmentObject private var appUIStateStore: AppUIStateStore
        @Environment(\.hasVerticalToolbar) private var hasVerticalToolbar
        @ObservedObject var store: DuoDemoStore

        private var usesVerticalBarItems: Bool {
            hasVerticalToolbar && store.layout == .stack
        }

        var body: some View {
            MailboxItemsListView(
                config: configuration,
                emptyView: { EmptyView() },
                emptyFolderBanner: .constant(nil),
                mailUserSession: .dummy,
                mailbox: nil,
                liquidComposeButton: {
                    MailboxLiquidComposeToolbarButton(
                        isHidden: store.layout == .split,
                        prefersPinnedPlacement: usesVerticalBarItems
                    ) {
                        store.isComposerPresented = true
                    }
                },
                liquidUnreadButton: {
                    MailboxLiquidUnreadToolbarButton(
                        state: .init(isSelected: store.isUnreadFilterOn, counterState: .known(unreadCount: store.unreadCount)),
                        prefersIconLabel: usesVerticalBarItems,
                        action: store.toggleUnreadFilter
                    )
                }
            )
            .toolbar {
                if !store.selectionState.hasItems {
                    MailboxLiquidUnreadToolbarButton(
                        state: .init(isSelected: store.isUnreadFilterOn, counterState: .known(unreadCount: store.unreadCount)),
                        prefersIconLabel: usesVerticalBarItems,
                        action: store.toggleUnreadFilter
                    )
                    MailboxLiquidComposeToolbarButton(
                        isHidden: store.layout == .split,
                        prefersPinnedPlacement: usesVerticalBarItems
                    ) {
                        store.isComposerPresented = true
                    }
                }
            }
            .modify { view in
                if usesVerticalBarItems {
                    view.mailboxTopBarToolbarItems(state: topBarState, action: { _ in })
                } else {
                    view.demoTopSafeAreaBar(state: topBarState)
                }
            }
            .safeAreaInset(edge: .top, spacing: 0) {
                if !usesVerticalBarItems {
                    DuoDemoBanner()
                }
            }
            .background(DS.Color.Background.norm)
            .navigationBarTitleDisplayMode(.inline)
            .mainToolbar(
                title: "Inbox",
                selectionMode: store.selectionState,
                showsMenuButton: store.layout == .stack,
                onEvent: { event in
                    switch event {
                    case .onOpenMenu:
                        appUIStateStore.toggleSidebar(isOpen: true)
                    case .onExitSelectionMode:
                        store.selectionModifier.exitSelectionMode()
                    case .onSearch, .onUpsell:
                        break
                    }
                },
                avatarView: {
                    DuoDemoAvatar()
                }
            )
        }

        private var topBarState: MailboxTopBarState? {
            store.selectionState.hasItems ? .selectionMode(.canSelectMoreItems) : nil
        }

        private var configuration: MailboxItemsListViewConfiguration {
            var config = MailboxItemsListViewConfiguration(
                dataSource: store.dataSource,
                selectionState: store.selectionState,
                itemTypeForActionBar: .conversation,
                systemLabel: .inbox
            )
            config.scrollAnchor = store.scrollAnchor
            config.cellEventHandler = .init(
                onCellEvent: { [weak store] event, item in
                    if case .onTap = event {
                        store?.open(item.conversationID)
                    }
                },
                onSwipeAction: nil
            )
            return config
        }
    }

    private extension View {
        @ViewBuilder
        func demoTopSafeAreaBar(state: MailboxTopBarState?) -> some View {
            if #available(iOS 26, *) {
                mailboxTopSafeAreaBar(state: state, action: { _ in })
            } else {
                self
            }
        }
    }

    private struct DuoDemoAvatar: View {
        var body: some View {
            Text("SU".notLocalized)
                .font(.caption2)
                .fontWeight(.semibold)
                .foregroundStyle(.white)
                .frame(width: 26, height: 26)
                .background(Circle().fill(Color.purple))
                .accessibilityLabel(Text("Sample User".notLocalized))
        }
    }

    /// Makes it obvious in every screenshot that this is sample data.
    private struct DuoDemoBanner: View {
        var body: some View {
            Text("Demo mode: sample data, no account".notLocalized)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundStyle(DS.Color.Text.weak)
                .frame(maxWidth: .infinity)
                .padding(.vertical, DS.Spacing.small)
                .background(DS.Color.Background.secondary)
        }
    }
#endif
