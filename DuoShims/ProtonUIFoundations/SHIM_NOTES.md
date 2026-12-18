# ProtonUIFoundations shim notes

Local stand-in for `gitlab.protontech.ch/apple/shared/ProtonUIFoundations` (upstream pinned 1.4.x).
Package, product and target are all named `ProtonUIFoundations`.

Dependencies:
- `../../Modules/InboxDesignSystem` (DS colors, spacing, radii, icons, `Bundle.designSystem`)
- `swift-collections` exact 1.3.0, product `OrderedCollections` (same URL and version as InboxCoreUI)

No resources of its own. `Theme.icon.*` loads images from the InboxDesignSystem asset catalog.

Starting point: the last in-repo versions of the files moved out in f8b06633, bf846f54 and ad12167b,
updated to match today's call sites. Everything here is a real, working UI implementation. Nothing is stubbed.

## Public symbols

| Symbol | Used in (example) | Behavior |
|---|---|---|
| `Toast` (struct, Hashable, `@unchecked Sendable`), with `id`, `title`, `message`, `button`, `style`, `duration` | App/Sources/UI/Actions/Models/Toast+InformationToasts.swift | real. `==`/hash ignore `id` |
| `Toast.init(id:title:message:button:style:duration: Toast.Duration)` | InboxComposer/.../Toast+Composer.swift | real |
| `Toast.Duration` (`.custom(TimeInterval)`, `.short` 1.5 s, `.medium` 3 s, `.long` 8 s, `timeInterval`) | App/Sources/UI/Actions/Send/SendResultPresenter.swift | real |
| `Toast.Button(type:action:)`, `.type`, `.action` | InboxCoreUI/Sources/Toasts/Toast+InformationUndo.swift | real |
| `Toast.Style` (`error`, `information`, `success`, `warning`) | InboxComposer/.../Toast+Composer.swift | real |
| `Toast.ButtonType` (`largeBottom(buttonTitle:)`, `smallTrailing(content:)`), `Toast.ButtonType.ContentType` (`image(ImageResource)`, `title(String)`) | App/Tests/Utils/Toast+SimulateUndoAction.swift | real |
| `Toast.comingSoon`, `Toast.error(message:duration:)`, `Toast.information(message:duration:)` | App/Sources/UI/Views/ViewModifiers/MainToolbar.swift | real (`comingSoon` text is the literal "Coming soon") |
| `ToastStateStore` (`@MainActor`, ObservableObject), `init(initialState:)`, `state`, `present(toast:)`, `dismiss(toast:)`, `dismiss(withID:)` | App/Sources/App/ProtonMailApp.swift | real |
| `ToastStateStore.State` (`toasts: OrderedSet<Toast>`, `toastHeights`, `bottomBar`, `maxToastHeight`, `.initial`), `State.BottomBar` | App/Sources/UI/Screens/Mailbox/MailboxScreen.swift | real |
| `ToastSceneView(dispatchAfter:)` | App/Sources/App/SceneDelegate.swift | real. Auto-dismisses after `duration` via the injected `dispatchAfter`, swipe down to dismiss |
| `View.trackBottomSafeAreaForToast()` | App/Sources/UI/Screens/ConversationDetail/ConversationBottomToolbar.swift | real. Needs a `ToastStateStore` environment object. Reports the bottom safe area (toolbar included) so toasts sit above the bottom bar |
| `ToastView(model:didSwipeDown:)` | InboxCoreUI/Tests/Snapshots/Toasts/ToastViewSnapshotTests.swift | real |
| `ToastViewPreviewProvider.*` (8 sample toasts) | InboxCoreUI/Tests/Snapshots/Toasts/ToastSceneViewSnapshotTests.swift | real |
| `Animation.toastAnimation` | App/Sources/UI/Screens/Mailbox/MailboxScreen.swift | real |
| `FormList(collection:style:elementContent:)`, `FormListStyle` (`.separator(_)`, `.noSeparator`), `FormListSeparator` (`.normLeftPadding`, `.invertedNoPadding`) | App/Sources/UI/Screens/Settings/SettingsScreen.swift | real. Default style `.separator(.invertedNoPadding)` |
| `FormSection(header:footer:content:)` | App/Sources/UI/Screens/AppSettings/AppSettingsScreen.swift | real |
| `FormSmallButton(title:rightSymbol:action:)`, `FormSmallButton.Symbol` (`.checkmark`, `.chevronRight`, `init(name:color:)`) | App/Sources/UI/Screens/AppSettings/AutoLock/AutoLockScreen.swift | real |
| `FormSwitchView(title:isOn:)` | App/Sources/UI/Screens/ReportProblem/ReportProblemScreen.swift | real |
| `FormTextInput(title:placeholder:footer:text:validation:inputType:)`, `FormTextInput.InputType` (`.secureOneline(_)`, `.multiline`), `FormTextInput.ValidationStatus` (`.ok`, `.failure(String)`, `isFailure`, `isSuccess`) | App/Sources/UI/Screens/AppSettings/PIN/EnterPINView.swift | real |
| `Binding<FormTextInput.ValidationStatus>.noValidation` | App/Sources/UI/Screens/ReportProblem/ReportProblemScreen.swift | real |
| `SecureInput(configuration:text:isSecure:)`, `SecureInput.Configuration(font:alignment:placeholder:keyboardType:allowedCharacters:)` | InboxCoreUI/Sources/Lock/PIN/PINLockScreen.swift | real (UITextField wrapper) |
| `SFSymbol` (String raw values, 34 cases) | App/Sources/UI/Screens/Mailbox/MailboxBars/MailboxBarsState.swift | real |
| `Image(symbol:)`, `UIImage(symbol:)` | App/Sources/Model/Actions/Action.swift, InboxComposer/.../SpinnerButton.swift | real |
| `Theme.icon.{lock, lockLayers, securityKey, cardIdentity, storage}` (`ImageResource`) | App/Sources/UI/Screens/Settings/Models/AccountSettings.swift | real, mapped to DS assets `ic-lock`, `ic-lock-layers`, `ic-key`, `ic-card-identity`, `ic-storage` |
| `Theme.radius.{small, medium, large, extraLarge}` (`CGFloat`) | App/Sources/UI/Views/ViewModifiers/MainToolbar.swift | real, values from `DS.Radius` |
| `ForEachEnumerated(_:id:content:)` | App/Sources/UI/Onboarding/OnboardingScreen.swift | real |
| `ForEachLast(collection:content:)` | InboxCoreUI/Sources/Views/BadgeView/BadgesView.swift | real |
| `DefaultPressedButtonStyle()` | App/Sources/UI/Screens/Settings/SettingsScreen.swift | real |
| `View.roundedRectangleStyle()` | InboxCoreUI/Sources/FormBigButton.swift | real (clip to `DS.Radius.extraLarge`) |
| `Binding.readonly(get:)` | App/Sources/UI/Screens/AppSettings/PIN/PINScreen.swift | real |
| `EdgeInsets(vertical:horizontal:)` | InboxCoreUI/Sources/Banners/Views/BannerView.swift | real |
| `String.empty` | App/Sources/UI/Screens/AppSettings/AppProtection/AppProtectionSelectionScreen.swift | real |
| `LocalizedStringResource.string` | used everywhere, e.g. InboxCoreUI/Sources/Clipboard.swift | real (`String(localized:)`) |
| `Color(hex:)`, `Color.toHex()` | InboxCoreUI/Sources/UIKit/UIColor+Hex.swift, InboxCoreUI/Tests/Color_HexTests.swift | real |
| `CloseButton(size:action:)` | not used today (was moved here in ad12167b) | real |

## Deliberately NOT provided (defined elsewhere, a duplicate would be ambiguous)

- `NestedObservableObject`: comes from `ProtonCoreUtilities` (ComposerModel.swift does `import struct ProtonCoreUtilities.NestedObservableObject`, MailboxModel.swift imports both modules).
- `ButtonIcon`, `Button(_:image: SFSymbol/ButtonIcon)`, `ButtonFactory`: InboxCoreUI/Sources/Button+Icon.swift.
- `Toast.informationUndo`: InboxCoreUI/Sources/Toasts/Toast+InformationUndo.swift.
- `SecureInput.Configuration.default` / `.pinSettingsInput` / `.pinLock`: InboxCoreUI/Sources/Views/SecureInput.Configuration+Predefined.swift.
- `Dispatcher`: InboxCore. `View.modify`, `View.onLoad`, `View.square`, `ProtonSpinner`: InboxCoreUI. `ProtonRefreshControl`, `ProtonOfficialBadgeView`: App.
- `SystemLabel`: a proton_app_uniffi type (used in files that don't import this package).

## Notes for the coordinator

- Upstream, InboxCoreUI, InboxContacts, InboxRSVP, InboxComposer, InboxIAP and App import ProtonUIFoundations without
  declaring it in their Package.swift. They got it transitively through ProtonCoreET (AccountLogin etc.).
  So either the ProtonCoreET shim depends on this package, or each of those packages/targets lists it directly.
- `Color(hex:)` / `toHex()` live here because upstream deleted InboxCoreUI's copy in 0c5a6c23 while
  InboxCoreUI/Sources/UIKit/UIColor+Hex.swift still calls `Color(hex:)` with only SwiftUI/UIKit imported. They must come
  from a private dependency. If the ProtonCoreET shim also defines `Color(hex:)`, `LocalizedStringResource.string`,
  `String.empty`, `Binding.readonly` or `Image(symbol:)`, delete one copy, or call sites become ambiguous.
- Tests use `@testable import ProtonUIFoundations`; that works because Debug builds enable testability.

## Unsure (signature guesses)

1. `FormList` style type: the call sites only show `style: .separator(.normLeftPadding)` and the default. I named the enum
   `FormListStyle` with an extra `.noSeparator` case. The default `.separator(.invertedNoPadding)` is inferred from
   InboxContacts, which used `.invertedNoPadding` before the move.
2. `trackBottomSafeAreaForToast()` behavior is my design: it reads `safeAreaInsets.bottom` of the modified view, and
   `ToastSceneView` adds `max(0, tracked - own window inset)`. Upstream's real logic is unknown.
   It uses `@EnvironmentObject`, so it crashes if no `ToastStateStore` is injected (same as the old in-repo code).
3. `ToastStateStore` is `@MainActor` (as the in-repo version was). All current call sites are on the main actor.
4. `Toast` and `Toast.Button` are `@unchecked Sendable` because `action` is a non-Sendable `() async -> Void`.
5. `Theme.icon.securityKey` maps to DS `ic-key`; DS has no security-key icon. `Theme.icon` / `Theme.radius` are
   static computed properties that return small structs (call sites only need `Theme.icon.x` to be an
   `ImageResource` and `Theme.radius.large` to be a `CGFloat`).
6. `ToastView` and `ToastViewPreviewProvider` are public; upstream may have kept them internal (tests use `@testable`).
7. `ForEachLast` content and `FormList` element content are `@ViewBuilder` closures (more permissive than the old code).
