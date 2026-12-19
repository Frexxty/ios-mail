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
import StoreKit

/// The parts of `StoreKit.Product` that PaymentsNG reads. Tests provide their own stub products.
public protocol ProductProtocol: Sendable {
    var displayName: String { get }
    var description: String { get }
    var price: Decimal { get }
    var priceFormatStyle: Decimal.FormatStyle.Currency { get }
    var id: String { get }
    var subscription: Product.SubscriptionInfo? { get }

    func purchase(options: Set<Product.PurchaseOption>) async throws -> Product.PurchaseResult
}

extension ProductProtocol {
    /// The price formatted in the product's currency, for example "$4.99".
    public var displayPrice: String {
        priceFormatStyle.format(price)
    }
}

/// A plan instance (one billing cycle) together with its App Store product.
public struct ComposedPlan: Sendable {
    public let plan: AvailablePlan
    public let instance: AvailablePlanInstance
    public let product: any ProductProtocol

    public init(plan: AvailablePlan, instance: AvailablePlanInstance, product: any ProductProtocol) {
        self.plan = plan
        self.instance = instance
        self.product = product
    }

    /// App Store price divided by the number of months in the billing cycle.
    public var storePricePerMonth: Decimal {
        guard instance.cycle > 0 else { return product.price }
        return product.price / Decimal(instance.cycle)
    }

    /// `storePricePerMonth` formatted in the product's currency.
    public var pricePerMonthLabel: String {
        product.priceFormatStyle.format(storePricePerMonth)
    }

    /// Percentage saved per month compared with `other`, rounded to a whole number.
    /// Returns nil when this plan doesn't cost less per month.
    public func discount(comparedTo other: ComposedPlan) -> Int? {
        let referencePrice = other.storePricePerMonth
        guard referencePrice > 0 else { return nil }

        let percentage = (referencePrice - storePricePerMonth) / referencePrice * 100
        let wholePercentage = Int(NSDecimalNumber(decimal: percentage).doubleValue.rounded())

        return wholePercentage > 0 ? wholePercentage : nil
    }
}
