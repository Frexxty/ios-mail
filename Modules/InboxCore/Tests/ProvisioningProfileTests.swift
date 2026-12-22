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
import Testing

@testable import InboxCore

struct ProvisioningProfileTests {
    @Test
    func readsAppGroupsFromTheSignedBlob() {
        let plist = """
            <?xml version="1.0" encoding="UTF-8"?>
            <plist version="1.0"><dict><key>Entitlements</key><dict>
            <key>com.apple.security.application-groups</key>
            <array><string>group.example.one</string><string>group.example.two</string></array>
            </dict></dict></plist>
            """
        var data = Data([0x30, 0x82, 0xff, 0x00])
        data.append(Data(plist.utf8))
        data.append(Data([0xde, 0xad, 0xbe, 0xef]))

        #expect(ProvisioningProfile.appGroups(inProfile: data) == ["group.example.one", "group.example.two"])
    }

    @Test
    func returnsNothingWithoutAppGroups() {
        let plist = "<?xml version=\"1.0\"?><plist version=\"1.0\"><dict><key>Entitlements</key><dict/></dict></plist>"
        #expect(ProvisioningProfile.appGroups(inProfile: Data(plist.utf8)).isEmpty)
        #expect(ProvisioningProfile.appGroups(inProfile: Data("garbage".utf8)).isEmpty)
    }
}
