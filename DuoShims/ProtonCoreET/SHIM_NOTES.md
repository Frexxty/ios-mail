# ProtonCoreET shim notes

> **Updated for sideloading.** The sections below describe the first version, which had no sign-in. Since then:
> - `AccountAuthCoordinator` restores the stored session, `accountView()` is a working `SignInScreen` (password,
>   authenticator code, mailbox password) on top of the SDK's `LoginFlow`, and `signOutPrimaryAccount()` signs out.
> - `AccountChallengeCoordinator` shows Proton's human verification page and returns its token.
> - The avatar opens `AccountSheet` (name, address, sign out).
> - Still missing: several accounts, sign-up, security keys, QR sign-in, password change, legacy session migration.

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

## Checked against the generated bindings

I checked these against the bindings from CI run 50284707993 (`/srv/ai/work/protonmail-ios-notes/uniffi/`, SDK 0.165.4):

- `protocol ChallengeNotifier: AnyObject, Sendable { func onChallenge(server: ChallengeServer, payload: ChallengePayload) async -> ChallengeResponse }`. The `ChallengeResponse` cases are `success(token:ttype:)`, `failure` and `cancelled`.
- `protocol DeviceInfoProvider: AnyObject, Sendable { func getDeviceInfo() async -> DeviceInfo }`, plus the `DeviceInfo` memberwise init (with `timezoneOffset: Int32` and `storage: Double`).
- `MailSession.getPrimaryAccount() async -> MailSessionGetPrimaryAccountResult` (`.ok(StoredAccount?)`), `StoredAccount.details() -> AccountDetails` and `AccountDetails.avatarInformation.text`.
- `MailUserSession.userSettings() async -> MailUserSessionUserSettingsResult` (`.ok(UserSettings)`) and `Password.mode: UInt32`.
- The field order and enum cases of the `UserSettings` init.
- `MailSession(noPointer: MailSession.NoPointer())`, and `MigrationData` (in mail_account_uniffi.swift, same `proton_app_uniffi` module).

## Unsure (signature guesses)

1. **`UserSettings.mock()`.** The real one is used only by `SettingsScreenSnapshotTests`, and I'm guessing it lives in AccountLogin. Mine sits in the AccountLogin target, so if it fails to compile it breaks the app build. Deleting the file only affects that test.
2. **Module choice for `ScanQRCodeInstructionsView`.** I put it in AccountLogin; AccountPassword is the other candidate. `SettingsRoute.swift` imports both, so either compiles. Its view-model type name is a guess: the call site only uses `.init(dependencies: .init(mailUserSession:productName:))`.
3. **`withDuplicateAccountAlert`.** It's in AccountManager because `ProtonMailApp.swift` imports AccountManager and not AccountLogin. Upstream it may live in AccountLogin.
4. **`PasswordChange.Mode` payload type.** I assumed `MailUserSession` directly. Upstream it may be a protocol. The `State` callback label `onNavigate` is my own name: the call site uses a trailing closure.
5. **`MailUserSession.hasMailboxPassword()`.** Nothing in the repo or the SDK defines it, so I assumed it comes from AccountPassword (or AccountLogin) as an extension. If ProtonUIFoundations also defines it, delete one.
6. **`NestedObservableObject`.** It uses the `_enclosingInstance` subscript, the same way `@Published` does. It relies on `self.x = ...` in `init` being rewritten to `init(wrappedValue:)`, as `@Published` properties are.
7. **`AccountAuthCoordinator` is not `@MainActor`.** `AppContext.setupAccountBindings()` reads `$primaryAccountSession` from a nonisolated method. Only its view-returning methods are `@MainActor`.
8. **The AccountLogin -> ProtonUIFoundations dependency.** It needs the ProtonUIFoundations shim to exist at `DuoShims/ProtonUIFoundations`, with product `ProtonUIFoundations`, and not depend on ProtonCoreET.
9. **Extension members from the real ProtonCoreUtilities that leak into other modules through transitive imports.** I couldn't enumerate them. Grepping for common helpers (`[safe:]`, `isNotEmpty`, `@Atomic`) found nothing. Any that exist will show up as "no member" errors.
