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

import DeveloperToolsSupport
import Foundation
import InboxDesignSystem

/// Shared Proton design tokens that are not part of `DS`.
///
/// The icons point at images in the InboxDesignSystem asset catalog.
public enum Theme {
    public static var icon: Icons { Icons() }
    public static var radius: Radii { Radii() }

    public struct Icons: Sendable {
        public let cardIdentity = ImageResource(name: "ic-card-identity", bundle: .designSystem)
        public let lock = ImageResource(name: "ic-lock", bundle: .designSystem)
        public let lockLayers = ImageResource(name: "ic-lock-layers", bundle: .designSystem)
        public let securityKey = ImageResource(name: "ic-key", bundle: .designSystem)
        public let storage = ImageResource(name: "ic-storage", bundle: .designSystem)

        public init() {}
    }

    public struct Radii: Sendable {
        public let small: CGFloat = DS.Radius.small
        public let medium: CGFloat = DS.Radius.medium
        public let large: CGFloat = DS.Radius.large
        public let extraLarge: CGFloat = DS.Radius.extraLarge

        public init() {}
    }
}
