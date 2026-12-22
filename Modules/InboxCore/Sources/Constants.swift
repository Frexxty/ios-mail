// Copyright (c) 2025 Proton Technologies AG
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

public enum AppGroup {
    /// The group the official app uses.
    private static let official = "group.me.proton.mail"

    /// Mail app group identifier to access shared resources.
    ///
    /// A re-signed build may only be granted other groups, so this falls back to the first usable group listed in
    /// the provisioning profile it was signed with. The app and its extensions pick the same one as long as they
    /// are signed with the same groups.
    public static let mail: String = {
        let candidates = [official] + ProvisioningProfile.embeddedAppGroups().sorted()
        return candidates.first(where: isUsable) ?? official
    }()

    /// `false` when this build has no app group at all. The app then keeps its data in its own container and the
    /// share and notification extensions can't see it.
    public static let isShared = isUsable(mail)

    private static func isUsable(_ identifier: String) -> Bool {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: identifier) != nil
    }
}

enum ProvisioningProfile {
    static func embeddedAppGroups(in bundle: Bundle = .main) -> [String] {
        guard let url = bundle.url(forResource: "embedded", withExtension: "mobileprovision"),
            let data = try? Data(contentsOf: url)
        else { return [] }
        return appGroups(inProfile: data)
    }

    /// A provisioning profile is a signed (CMS) blob with a plain XML property list inside.
    static func appGroups(inProfile data: Data) -> [String] {
        guard let start = data.range(of: Data("<?xml".utf8)),
            let end = data.range(of: Data("</plist>".utf8), in: start.lowerBound..<data.endIndex),
            let plist = try? PropertyListSerialization.propertyList(
                from: data.subdata(in: start.lowerBound..<end.upperBound), format: nil) as? [String: Any],
            let entitlements = plist["Entitlements"] as? [String: Any]
        else { return [] }
        return entitlements["com.apple.security.application-groups"] as? [String] ?? []
    }
}
