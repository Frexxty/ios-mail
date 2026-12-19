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

// Plan models as returned by the Proton payments API. They are plain data: nothing in this build
// creates them except previews and tests.

/// Response of the "available plans" endpoint.
public struct AvailablePlans: Hashable, Sendable {
    public let plans: [AvailablePlan]

    public init(plans: [AvailablePlan]) {
        self.plans = plans
    }
}

public struct AvailablePlan: Hashable, Sendable {
    public let description: String?
    public let instances: [AvailablePlanInstance]
    /// Internal plan name, for example "mail2022" or "bundle2022".
    public let name: String
    public let state: Int
    public let type: Int
    /// User-facing plan name, for example "Mail Plus".
    public let title: String
    public let features: Int
    public let entitlements: [Entitlement]
    public let decorations: [Decoration]
    public let id: String?
    public let services: Int

    public init(
        description: String?,
        instances: [AvailablePlanInstance],
        name: String,
        state: Int,
        type: Int,
        title: String,
        features: Int,
        entitlements: [Entitlement],
        decorations: [Decoration],
        id: String?,
        services: Int
    ) {
        self.description = description
        self.instances = instances
        self.name = name
        self.state = state
        self.type = type
        self.title = title
        self.features = features
        self.entitlements = entitlements
        self.decorations = decorations
        self.id = id
        self.services = services
    }
}

/// One billing cycle of a plan.
public struct AvailablePlanInstance: Hashable, Sendable {
    public struct Vendors: Hashable, Sendable {
        public struct Vendor: Hashable, Sendable {
            /// StoreKit product identifier.
            public let productID: String
            public let customerID: String?

            public init(productID: String, customerID: String?) {
                self.productID = productID
                self.customerID = customerID
            }
        }

        public let apple: Vendor?

        public init(apple: Vendor?) {
            self.apple = apple
        }
    }

    public let price: [Price]
    public let description: String
    /// Length of the billing cycle in months.
    public let cycle: Int
    public let periodEnd: Int
    public let vendors: Vendors

    public init(price: [Price], description: String, cycle: Int, periodEnd: Int, vendors: Vendors) {
        self.price = price
        self.description = description
        self.cycle = cycle
        self.periodEnd = periodEnd
        self.vendors = vendors
    }
}

public struct Price: Hashable, Sendable {
    /// Amount in minor units (cents).
    public let current: Int
    /// ISO currency code, for example "USD".
    public let currency: String
    public let id: String

    public init(current: Int, currency: String, id: String) {
        self.current = current
        self.currency = currency
        self.id = id
    }
}

public enum Entitlement: Hashable, Sendable {
    case progress(ProgressEntitlement)
    case description(DescriptionEntitlement)
}

public enum EntitlementType: String, Hashable, Sendable {
    case description
    case progress
    case empty
}

/// A line of text with an icon, for example "15 GB storage".
public struct DescriptionEntitlement: Hashable, Sendable {
    public let type: EntitlementType
    public let text: String
    /// Icon name without the "ic-" prefix, for example "storage".
    public let iconName: String
    public let hint: String?

    public init(type: EntitlementType, text: String, iconName: String, hint: String?) {
        self.type = type
        self.text = text
        self.iconName = iconName
        self.hint = hint
    }
}

/// A usage bar, for example storage used out of the plan's quota.
public struct ProgressEntitlement: Hashable, Sendable {
    public let type: EntitlementType
    public let text: String
    public let min: Int
    public let max: Int
    public let current: Int

    public init(type: EntitlementType, text: String, min: Int, max: Int, current: Int) {
        self.type = type
        self.text = text
        self.min = min
        self.max = max
        self.current = current
    }
}

/// Visual badge attached to a plan (for example "best value"). The app never reads its contents.
public struct Decoration: Hashable, Sendable {
    public let type: String

    public init(type: String) {
        self.type = type
    }
}

/// The user's current subscription.
public struct CurrentSubscriptionResponse: Hashable, Sendable {
    /// Internal plan name, for example "mail2022".
    public let name: String?
    /// Billing cycle in months.
    public let cycle: Int?

    public init(name: String?, cycle: Int?) {
        self.name = name
        self.cycle = cycle
    }
}
