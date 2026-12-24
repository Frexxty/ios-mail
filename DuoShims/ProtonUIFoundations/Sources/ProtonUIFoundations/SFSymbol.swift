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
import UIKit

/// SF Symbols used across the app. The raw value is the system symbol name.
public enum SFSymbol: String, Sendable, CaseIterable {
    case arrowCirclePath = "arrow.2.circlepath"
    case arrowClockwise = "arrow.clockwise"
    case arrowUpRightSquare = "arrow.up.right.square"
    case checkmark = "checkmark"
    case checkmarkCircleFill = "checkmark.circle.fill"
    case checkmarkSquare = "checkmark.square"
    case chevronDown = "chevron.down"
    case chevronLeft = "chevron.backward"
    case chevronRight = "chevron.right"
    case chevronUp = "chevron.up"
    case chevronUpChevronDown = "chevron.up.chevron.down"
    case deleteLeft = "delete.left"
    case eye = "eye"
    case eyeSlash = "eye.slash"
    case forward = "arrowshape.turn.up.forward"
    case infoCircle = "info.circle"
    case lock = "lock"
    case magnifier = "magnifyingglass"
    case minusCircleFill = "minus.circle.fill"
    case plus = "plus"
    case plusCircleFill = "plus.circle.fill"
    case rectanglePortraitAndArrowRight = "rectangle.portrait.and.arrow.right"
    case reply = "arrowshape.turn.up.backward"
    case replyAll = "arrowshape.turn.up.backward.2"
    case sofa = "sofa"
    case square = "square"
    case star = "star"
    case starFilled = "star.fill"
    case starSlash = "star.slash"
    case suitcase = "suitcase"
    case sunLeftHalfFilled = "sun.lefthalf.filled"
    case sunMax = "sun.max"
    case xmark = "xmark"
    case xmarkCircleFill = "xmark.circle.fill"
}

extension Image {
    public init(symbol: SFSymbol) {
        self.init(systemName: symbol.rawValue)
    }
}

extension UIImage {
    public convenience init(symbol: SFSymbol) {
        self.init(systemName: symbol.rawValue)!
    }
}
