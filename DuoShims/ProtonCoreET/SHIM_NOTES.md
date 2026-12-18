# ProtonCoreET shim notes

Stand-in for Proton's private `et-protoncore/platform/apple/ProtonCoreET` package. Package name `ProtonCoreET`, five library products (each one target of the same name): `AccountChallenge`, `AccountLogin`, `AccountManager`, `AccountPassword`, `ProtonCoreUtilities`.

Nobody can sign in with this build. No view asks for credentials, and the coordinators never create sessions.

## Target graph

```
ProtonCoreUtilities   (Foundation, Combine)
AccountChallenge   -> ProtonCoreUtilities, proton_app_uniffi
AccountLogin       -> AccountChallenge, ProtonCoreUtilities, InboxDesignSystem, ProtonUIFoundations, proton_app_uniffi
AccountManager     -> AccountLogin, ProtonCoreUtilities, InboxDesignSystem, proton_app_uniffi
AccountPassword    -> AccountLogin, ProtonCoreUtilities, InboxDesignSystem, proton_app_uniffi
```

Two of those edges exist only so modules resolve the way they did upstream. No shim code uses them:

- **AccountLogin -> ProtonUIFoundations.** InboxCoreUI, InboxContacts and InboxRSVP (and their test targets) `import ProtonUIFoundations`, but their Package.swift lists only `AccountLogin` from the private packages. The app target is in the same position: project.yml lists only the ProtonCoreET products and PaymentsUI. So the real AccountLogin pulls ProtonUIFoundations in transitively. If you'd rather add ProtonUIFoundations to those packages directly, delete this edge. The edge assumes the ProtonUIFoundations shim doesn't depend on ProtonCoreET, which would make a cycle.
- **AccountLogin -> AccountChallenge.** `TestableShareExtension/Sources/Uniffi/SessionHolder.swift` does `import AccountChallenge`. TestableShareExtension's Package.swift doesn't list ProtonCoreET. It only reaches it through InboxComposer -> InboxCoreUI -> AccountLogin.

The package paths are `../../ProtonPackages/proton_app_uniffi`, `../../Modules/InboxDesignSystem` and `../ProtonUIFoundations`.

## Public symbols

| Symbol | Module | Used in | Behavior |
|---|---|---|---|
| `NestedObservableObject<Value>` (property wrapper, `_enclosingInstance` subscript like `@Published`) | ProtonCoreUtilities | App `State/Mailbox/MailboxModel.swift`, InboxComposer `ComposerModel.swift` (`import struct ProtonCoreUtilities.NestedObservableObject`) | Real. Forwards the nested object's `objectWillChange` to the enclosing object's. |
| `ProcessInfo.isRunningSwiftUIPreviews` (static var) | ProtonCoreUtilities | App `App/AppMainEntryPoint.swift` | Real. Checks `XCODE_RUNNING_FOR_PREVIEWS == "1"`. |
| `AccountChallengeCoordinator: ChallengeNotifier` with `init(apiConfig: ApiConfig, appDetails: AppDetails)` and `onChallenge(server:payload:) async -> ChallengeResponse` | AccountChallenge | App `State/AppContext.swift` (passed as `hvNotifier:`) | Stub. Returns `.cancelled` for every challenge. |
| `ChallengePayloadProvider: DeviceInfoProvider` with `init()` and `getDeviceInfo() async -> DeviceInfo` | AccountChallenge | App `AppContext.swift`, TestableShareExtension `SessionHolder.swift` | Stub. Returns a `DeviceInfo` with empty strings, zeros, `false` and no keyboards. It collects no device data. |
| `AccountAuthCoordinator` (`ObservableObject`, `@unchecked Sendable`) | AccountLogin | App `AppContext.swift`, `ProtonMailApp.swift`, Settings, Home | See the next rows. |
| `init(productName: String, appContext: MailSession)` | AccountLogin | `AppContext.swift` | Stores both. |
| `@Published var primaryAccountSession: StoredSession?` | AccountLogin | `AppContext.setupAccountBindings()` (`$primaryAccountSession`) | Stub. Starts `nil` and stays there. |
| `var logFileUrlProvider: (() throws -> URL)?` | AccountLogin | `AppContext.swift` | Stored. Nothing reads it. |
| `primaryAccountSignedInSession() -> StoredSession?` | AccountLogin | `AppContext.start()` | Stub. Always `nil`. |
| `migrateLegacySessions(migrationPayloads: [MigrationData]) async throws` | AccountLogin | App `Services/LegacyMigration/LegacyMigrationService.swift` | Stub. Throws `AccountLoginUnavailableError`. |
| `@MainActor accountView() -> some View` | AccountLogin | `ProtonMailApp.swift` (no-session state) | Stub screen with the mail logo, "Proton Mail" and "Sign-in isn't available in this build: it needs Proton's private AccountLogin package." |
| `@MainActor securityKeyListView(userSettings: UserSettings) -> some View` | AccountLogin | Settings `SettingsRoute.swift` | Stub notice screen. |
| `static func mock() -> AccountAuthCoordinator` | AccountLogin | `SettingsScreen.swift` preview, App tests `HomeScreenModalFactoryTests`, `SettingsScreenSnapshotTests` | Uses `MailSession(noPointer: .init())`. |
| `AccountLoginUnavailableError` | AccountLogin | (thrown by `migrateLegacySessions`) | `LocalizedError` with the sign-in notice text. |
| `AccountFeatureUnavailableView(title:message:)` | AccountLogin | Shim-internal use across targets (public so AccountManager and AccountPassword can use it) | Real notice view built from DS colors. |
| `ScanQRCodeInstructionsView(viewModel:)`, `ScanQRCodeInstructionsViewModel(dependencies:)`, `ScanQRCodeInstructionsViewModel.Dependencies(mailUserSession:productName:)` | AccountLogin | Settings `SettingsRoute.swift` (`.scanQRCode`) | Stub notice screen. |
| `UserSettings.mock()` (static func, extension on the uniffi type) | AccountLogin | App tests `SettingsScreenSnapshotTests.swift` | Placeholder values, copied from InboxTesting's `UserSettings.settings(crashReports:telemetry:)`. |
| `AccountManagerCoordinator` (`@MainActor`, `ObservableObject`) with `init(appContext: MailSession, accountAuthCoordinator: AccountAuthCoordinator)` | AccountManager | `MailboxModel.swift` | Real, small. Loads the primary account's initials with `getPrimaryAccount()` the first time the avatar appears. |
| `AccountManagerCoordinator.avatarView() -> some View` | AccountManager | `MailboxScreen.swift` / `MainToolbar.swift` | Real. A brand-colored circle with the initials, or a person icon. Tapping it asks the switcher to open. |
| `View.withAccountManagerSwitcher(isPresented: Binding<Bool>, coordinator: AccountManagerCoordinator)` | AccountManager | `MailboxScreen.swift` | Avatar tap sets `isPresented`, which opens a sheet saying account management isn't available. |
| `View.withDuplicateAccountAlert(isPresented: Binding<Bool>, coordinator: AccountAuthCoordinator)` | AccountManager | `ProtonMailApp.swift` | Plain alert bound to `isPresented`. Nothing sets it, because nobody can sign in. |
| `PasswordChange` (enum namespace) | AccountPassword | Settings `SettingsScreen.swift`, `SettingsRoute.swift` | |
| `PasswordChange.Mode` with cases `singlePassword`, `loginPassword` and `mailboxPassword`, each holding a `MailUserSession` | AccountPassword | `SettingsScreen.swift` | |
| `PasswordChange.State` (`Hashable` by a UUID) with `init(mode:onNavigate: @escaping @MainActor (State?) -> Void)` | AccountPassword | `SettingsScreen.swift` (trailing closure), `SettingsRoute.changePassword(_)` | Stores the closure and never calls it. |
| `@MainActor PasswordChange.view(from: State) -> some View` | AccountPassword | `SettingsRoute.swift` | Stub notice screen. |
| `MailUserSession.hasMailboxPassword() async -> Bool` | AccountPassword | `SettingsScreen.swift` | Real. Returns `true` when `userSettings()` gives `password.mode == 2` (two-password mode), and `false` otherwise or on error. |

Not defined here on purpose:

- `ApiConfig.current`, `AppDetails.mail` and `.product` come from the repo (App and InboxCore extensions on uniffi types).
- `LocalizedStringResource.string` is used in InboxContacts `ActionError+LocalizedError.swift`, which imports AccountLogin. It belongs to ProtonUIFoundations (see recovered-uifoundations) and leaks into that file through the AccountLogin -> ProtonUIFoundations edge.
- `SignOutService.swift` imports AccountLogin but only uses uniffi's `signOutAll()`.
- `AppDelegate.swift` imports ProtonCoreUtilities, but it doesn't use any symbol from it.

## Unsure (signature guesses)

1. **uniffi callback protocol shapes.** I took these from the Rust source at tag `mail-uniffi-v0.165.4` (`mail-uniffi/src/core/verification.rs`, `core/device.rs`), not from generated Swift:
   - `protocol ChallengeNotifier { func onChallenge(server: ChallengeServer, payload: ChallengePayload) async -> ChallengeResponse }`
   - `protocol DeviceInfoProvider { func getDeviceInfo() async -> DeviceInfo }`
   - The `DeviceInfo` memberwise init: `language, timezone, timezoneOffset: Int32, model, brand, codename, uuid, country, rooted: Bool, fontScale: String, storage: Double, darkMode: Bool, keyboards: [String]`.
   If uniffi named the parameters differently, these are the first places to look.
2. **`MailSessionGetPrimaryAccountResult` case `.ok(StoredAccount?)`.** Matched with `if case .ok(let account) = await getPrimaryAccount(), let account`. This matches the repo's generated `.get()` in InboxCoreUI. `StoredAccount.details().avatarInformation.text` comes from the Rust `details()` and from the repo's `AccountDetails(name:email:avatarInformation:)`.
3. **`MailUserSession.userSettings()` result case `.ok(UserSettings)`** and `settings.password.mode`, compared with the integer literal `2`.
4. **`UserSettings.mock()`.** This is a copy of InboxTesting's initializer, with InboxTesting's `String.notUsed` replaced by `""`. I checked the field list against the Rust `UserSettings` record at 0.165.4. If the uniffi record differs, it breaks the main build (it lives in AccountLogin, not a test target). Deleting it only affects `SettingsScreenSnapshotTests`. Which module the real `mock()` lives in is also a guess.
5. **`MailSession(noPointer: .init())` in `AccountAuthCoordinator.mock()`.** This assumes uniffi's public `init(noPointer: NoPointer)`, which the repo uses for `MailUserSession`.
6. **Module choice for `ScanQRCodeInstructionsView`.** I put it in AccountLogin; AccountPassword is the other candidate. `SettingsRoute.swift` imports both, so either compiles. Its view-model type name is a guess: the call site only uses `.init(dependencies: .init(mailUserSession:productName:))`.
7. **`withDuplicateAccountAlert`.** It's in AccountManager because `ProtonMailApp.swift` imports AccountManager and not AccountLogin. Upstream it may live in AccountLogin.
8. **`PasswordChange.Mode` payload type.** I assumed `MailUserSession` directly. Upstream it may be a protocol that `MailUserSession` conforms to. The `State` callback label `onNavigate` is my own name: the call site uses a trailing closure.
9. **`NestedObservableObject`.** It assumes the upstream wrapper also uses the `_enclosingInstance` subscript, so that `self.x = ...` in `init` before the other stored properties are set gets rewritten to `init(wrappedValue:)`, as with `@Published`.
10. **`AccountAuthCoordinator` is not `@MainActor`.** `AppContext.setupAccountBindings()` reads `$primaryAccountSession` from a nonisolated method. Only its view-returning methods are `@MainActor`.
