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

/// Round "x" close button in the system style.
public struct CloseButton: View {
    let action: () -> Void
    let size: CGFloat

    public init(size: CGFloat = 24, action: @escaping () -> Void) {
        self.size = size
        self.action = action
    }

    public var body: some View {
        Button(
            action: action,
            label: {
                Image(symbol: .xmarkCircleFill)
                    .font(.system(size: size))
                    .symbolRenderingMode(.palette)
                    .foregroundStyle(Color(UIColor.secondaryLabel), Color(UIColor.tertiarySystemFill))
            }
        )
    }
}
