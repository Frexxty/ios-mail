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

import InboxDesignSystem
import SwiftUI

public struct FormListSeparator: Sendable {
    public let leadingPadding: CGFloat
    public let color: Color

    public init(leadingPadding: CGFloat, color: Color) {
        self.leadingPadding = leadingPadding
        self.color = color
    }
}

extension FormListSeparator {
    public static var invertedNoPadding: Self {
        .init(leadingPadding: .zero, color: DS.Color.BackgroundInverted.border)
    }

    public static var normLeftPadding: Self {
        .init(leadingPadding: DS.Spacing.large, color: DS.Color.Border.norm)
    }
}

public enum FormListStyle: Sendable {
    case separator(FormListSeparator)
    case noSeparator
}

/// A vertical list of rows on a rounded card, with separators between rows.
public struct FormList<Collection: RandomAccessCollection, ElementContent: View>: View {
    public let collection: Collection
    public let style: FormListStyle
    public let elementContent: (Collection.Element) -> ElementContent

    public init(
        collection: Collection,
        style: FormListStyle = .separator(.invertedNoPadding),
        @ViewBuilder elementContent: @escaping (Collection.Element) -> ElementContent
    ) {
        self.collection = collection
        self.style = style
        self.elementContent = elementContent
    }

    public var body: some View {
        LazyVStack(spacing: .zero) {
            ForEachLast(collection: collection) { element, isLast in
                VStack(spacing: .zero) {
                    elementContent(element)

                    if !isLast, let rowSeparator = separator {
                        rowSeparator.color
                            .frame(height: 1)
                            .padding(.leading, rowSeparator.leadingPadding)
                    }
                }
            }
        }
        .background(DS.Color.BackgroundInverted.secondary)
        .roundedRectangleStyle()
    }

    private var separator: FormListSeparator? {
        switch style {
        case .separator(let separator):
            separator
        case .noSeparator:
            nil
        }
    }
}
