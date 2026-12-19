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

import Foundation
import proton_app_uniffi

public struct TransactionsObserverConfiguration {
    public let rustSession: MailUserSession

    public init(rustSession: MailUserSession) {
        self.rustSession = rustSession
    }
}

/// Watches StoreKit transactions for the signed-in user.
public protocol TransactionsObserverProviding {
    func start() async throws
    func stop()
    func setConfiguration(_ configuration: TransactionsObserverConfiguration)
    func addTransactionInProgress(_ transactionId: UInt64)
    func removeTransactionInProgress(_ transactionId: UInt64)
    func generateTransactionLog() -> URL?
    func deleteLogs() async
}

/// Stub transactions observer. It keeps the configuration it's given but never listens to StoreKit,
/// so `start()` returns without doing anything and there is never a transaction log.
public final class TransactionsObserver: TransactionsObserverProviding, @unchecked Sendable {
    public static let shared = TransactionsObserver()

    private let lock = NSLock()
    private var configuration: TransactionsObserverConfiguration?

    public init() {}

    public func start() async throws {}

    public func stop() {
        lock.lock()
        configuration = nil
        lock.unlock()
    }

    public func setConfiguration(_ configuration: TransactionsObserverConfiguration) {
        lock.lock()
        self.configuration = configuration
        lock.unlock()
    }

    public func addTransactionInProgress(_ transactionId: UInt64) {}

    public func removeTransactionInProgress(_ transactionId: UInt64) {}

    public func generateTransactionLog() -> URL? {
        nil
    }

    public func deleteLogs() async {}
}
