# PaymentsNG shim

Stands in for Proton's private `PaymentsNG` (et-protoncore). Depends on `proton_app_uniffi` (`../../ProtonPackages/proton_app_uniffi`) because the managers take a `MailUserSession`.

Nothing here talks to StoreKit or the network. Every call that would needs one throws `PaymentsUnavailableError` ("Payments aren't available in this build (private Proton payments package).").

## Public symbols

| Symbol | Used in | Behavior |
|---|---|---|
| `PaymentsUnavailableError` (LocalizedError) | thrown by the stubs below | real |
| `ProtonPlansManagerError` (`.transactionCancelledByUser`, `.transactionUnknownError`) | InboxIAP/Sources/UpsellScreen/PurchaseActionPerformer.swift | real enum |
| `ProtonPlansManager` `init(rustSession:)`, `init(plansComposer:rustSession:)` | App/Sources/Payments/SubscriptionsScreen.swift, InboxIAP/Sources/Integration/UpsellCoordinator.swift | stub |
| `ProtonPlansManager.purchase(productId:) async throws` | InboxIAP/Sources/External/PlanPurchasing.swift | stub, throws |
| `ProtonPlansManager.getCurrentPlan() async throws -> CurrentSubscriptionResponse` | App/Sources/Payments/SubscriptionsScreen.swift | stub, throws |
| `PlansComposerProviding` (hasData, getStoreProducts, fetchProtonPlans, matchPlanToStoreProduct, fetchAvailablePlans, updateRemoteManager, fetchCurrentSubscription) | InboxIAP/Tests/Doubles/PlansComposerSpy.swift, UpsellCoordinator.swift | protocol |
| `PlansComposerRust(rustSession:)` | UpsellCoordinator.swift | stub: fetches throw, `hasData` false, `matchPlanToStoreProduct` nil |
| `RemoteManagerProviding` | PlansComposerSpy.swift | empty protocol |
| `ComposedPlan` (`plan`, `instance`, `product`, `storePricePerMonth`, `pricePerMonthLabel`, `discount(comparedTo:)`, `init(plan:instance:product:)`) | InboxIAP/Sources/UpsellScreen/UpsellScreenFactory.swift, Tests/TestData.swift | real arithmetic |
| `ProductProtocol` (+ `displayPrice` extension) | Tests/TestData.swift (ProductStub), UpsellScreenFactory.swift | protocol |
| `AvailablePlans` | PlansComposerSpy.swift | real struct |
| `AvailablePlan`, `AvailablePlanInstance` (+ `Vendors`, `Vendors.Vendor`), `Price` | Tests/TestData.swift, UpsellScreenFactory.swift | real structs |
| `Entitlement` (`.description`, `.progress`), `DescriptionEntitlement`, `ProgressEntitlement`, `EntitlementType`, `Decoration` | PlanTiles/*.swift, UpsellScreenFactory.swift, TestData.swift | real types |
| `CurrentSubscriptionResponse` (`name: String?`, `cycle: Int?`) | SubscriptionsScreen.swift | real struct |
| `TransactionsObserverProviding`, `TransactionsObserverConfiguration(rustSession:)` | App/Sources/Payments/PaymentsService.swift, App/Tests/.../PaymentsServiceTests.swift | protocol / struct |
| `TransactionsObserver.shared` | PaymentsService.swift, App/Sources/UI/Screens/Home/HomeScreen.swift | stub: `start()` does nothing, `generateTransactionLog()` returns nil |

Upsell eligibility isn't in this package. It comes from the Rust SDK (`MailUserSession.upsellEligibility()`, read by App/Sources/Payments/UpsellEligibilityPublisher.swift), so this shim can't force it to "not eligible".

## Unsure

- `ProtonPlansManager.purchase(productId:)` returns `Void`. The call site discards the result (`_ = try await`), so the real return type is unknown.
- `AvailablePlan` field types are guesses from TestData.swift: `name` and `title` non-optional, `description` and `id` optional, `state`/`type`/`features`/`services` Int. `Decoration` contents are invented (`type: String`); call sites only pass `[]`.
- `EntitlementType` cases other than `.empty`, and the whole `ProgressEntitlement` type, are guesses. `.progress` exists so the `default:` branch in UpsellScreenFactory isn't dead code.
- `AvailablePlanInstance` and its nested `Vendors`/`Vendor` names are invented. Call sites only use `.init(...)`.
- `TransactionsObserverProviding.start()` is `async throws`. The test spy implements a non-throwing `async` version, which still conforms.
- `PlansComposerRust.fetchAvailablePlans()` throws instead of returning `[]`. With `[]` the upsell screen would fail with "plan not found". The thrown error gives a clearer toast.
- `StoreKit.Product` is not declared to conform to `ProductProtocol`. Nothing in the repo needs it, and leaving it out avoids isolation mismatches with newer SDKs.
