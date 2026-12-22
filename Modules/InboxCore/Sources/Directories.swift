//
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

public extension FileManager {
    var appGroupDirectory: URL {
        // Without a shared group (re-signed build whose profile has none) use the app's own container.
        containerURL(forSecurityApplicationGroupIdentifier: AppGroup.mail)
            ?? URL.applicationSupportDirectory.appending(path: "unshared-group", directoryHint: .isDirectory)
    }

    var sharedCacheDirectory: URL {
        appGroupDirectory.appending(path: "cache", directoryHint: .isDirectory)
    }

    var sharedSupportDirectory: URL {
        appGroupDirectory.appending(path: "support", directoryHint: .isDirectory)
    }
}
