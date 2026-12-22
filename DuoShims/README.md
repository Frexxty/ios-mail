# DuoShims

This fork builds Proton Mail for the iPhone Duo simulator without access to Proton's internal GitLab. The app
depends on four private Swift packages that nobody outside Proton can fetch, so this folder holds small local
stand-ins that provide only the API the app calls.

| Package | Upstream source | What the stand-in does |
|---|---|---|
| `ProtonUIFoundations` | gitlab.protontech.ch/apple/shared/ProtonUIFoundations | Working UI helpers: toasts, form rows, `SFSymbol`, `Theme`, small view helpers. Most of it is the last in-repo version of those files, recovered from upstream history (commit `f8b06633^`, Nov 2025) and adjusted to today's call sites. |
| `ProtonCoreET` | et-protoncore (AccountLogin, AccountManager, AccountPassword, AccountChallenge, ProtonCoreUtilities) | A replacement sign-in screen on top of the public Rust SDK's `LoginFlow` (password, authenticator code, mailbox password), Proton's own human verification page in a sheet, and an account sheet with sign-out. One account only. Password change, security keys and QR sign-in show "not available in this build". |
| `PaymentsNG`, `PaymentsUI` | et-protoncore Payments | No StoreKit, no network. Purchases and plan fetches throw `PaymentsUnavailableError`; the subscription screen says subscriptions aren't available. |

Nothing here implements encryption. The sign-in screen passes the password to the SDK, which does the authentication
(SRP) and the key handling, and doesn't store or log it. The Rust Mail SDK (`proton_app_uniffi`) is the
real one, built from the public `ProtonMail/clients` repository at the tag in `mail-sdk-version` (see
`scripts/duo/build-uniffi.sh`).

There is no Proton account in CI, so the screenshots come from the Debug-only demo mode (`-DuoDemo YES`,
`Modules/App/Sources/Demo`), which renders the app's real screens with sample data.

The paths in `project.yml` and in the `Package.swift` files of InboxContacts, InboxCoreUI, InboxIAP, InboxRSVP and
TestableShareExtension point here instead of `ProtonPackages/et-protoncore` or the GitLab URL; each change is
marked with a comment.

Each package has a `SHIM_NOTES.md` listing every symbol it provides and which signatures had to be guessed.
