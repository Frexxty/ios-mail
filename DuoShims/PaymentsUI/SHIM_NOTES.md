# PaymentsUI shim

Stands in for Proton's private `PaymentsUI`. Depends on `../PaymentsNG` and `proton_app_uniffi`.

## Public symbols

| Symbol | Used in | Behavior |
|---|---|---|
| `PresentationMode` (`.modal`, `.push`) | App/Sources/Payments/SubscriptionsScreen.swift (as `PaymentsUI.PresentationMode`), HomeScreenModalFactory.swift, Settings/SettingsRoute.swift | real enum |
| `AvailablePlansViewModel(appVersion:presentationMode:rustSession:)`, `transactionProgress: AnyPublisher<TransactionProgress, Never>` | SubscriptionsScreen.swift | stub, the publisher never emits |
| `TransactionProgress` (`.transactionInProgress`, `.transactionCompleted`) | SubscriptionsScreen.swift | real enum |
| `AvailablePlansView(viewModel:)` | SubscriptionsScreen.swift | shows "Subscriptions aren't available in this build (private Proton payments package)". In `.modal` mode it wraps that in a NavigationStack with a Close button |

## Unsure

- `TransactionProgress` might live in PaymentsNG upstream. SubscriptionsScreen imports both modules, so either place compiles. `.transactionInProgress` is invented. The call site only needs `.transactionCompleted` and `Equatable`.
- `transactionProgress` might be a different publisher type upstream (for example a `PassthroughSubject`). `onReceive` accepts any publisher whose failure type is `Never`.
