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

import SwiftUI

/// `ForEach` that tells the content whether the element is the last one.
public struct ForEachLast<Collection: RandomAccessCollection, Content: View>: View {
    public let collection: Collection
    public let content: (Collection.Element, Bool) -> Content

    public init(collection: Collection, @ViewBuilder content: @escaping (Collection.Element, Bool) -> Content) {
        self.collection = collection
        self.content = content
    }

    public var body: some View {
        ForEachEnumerated(collection, id: \.offset) { element, index in
            content(element, index == collection.count - 1)
        }
    }
}
