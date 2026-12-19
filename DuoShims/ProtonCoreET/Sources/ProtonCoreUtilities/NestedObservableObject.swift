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

import Combine

/// Property wrapper for an `ObservableObject` stored inside another `ObservableObject`.
/// Whenever the nested object is about to change, the enclosing object's `objectWillChange` fires too,
/// so SwiftUI views observing the enclosing object refresh.
///
/// It only works on properties of classes that conform to `ObservableObject` (like `@Published`).
@propertyWrapper
public struct NestedObservableObject<Value: ObservableObject> where Value.ObjectWillChangePublisher == ObservableObjectPublisher {
    private var value: Value
    private var subscription: AnyCancellable?

    public init(wrappedValue: Value) {
        self.value = wrappedValue
    }

    @available(*, unavailable, message: "@NestedObservableObject is only available on properties of classes conforming to ObservableObject")
    public var wrappedValue: Value {
        get { fatalError("@NestedObservableObject wrappedValue is never accessed directly") }
        set { fatalError("@NestedObservableObject wrappedValue is never accessed directly") }
    }

    public static subscript<EnclosingSelf: ObservableObject>(
        _enclosingInstance instance: EnclosingSelf,
        wrapped wrappedKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Value>,
        storage storageKeyPath: ReferenceWritableKeyPath<EnclosingSelf, NestedObservableObject<Value>>
    ) -> Value where EnclosingSelf.ObjectWillChangePublisher == ObservableObjectPublisher {
        get {
            if instance[keyPath: storageKeyPath].subscription == nil {
                instance[keyPath: storageKeyPath].forwardChanges(to: instance.objectWillChange)
            }
            return instance[keyPath: storageKeyPath].value
        }
        set {
            instance.objectWillChange.send()
            instance[keyPath: storageKeyPath].value = newValue
            instance[keyPath: storageKeyPath].forwardChanges(to: instance.objectWillChange)
        }
    }

    private mutating func forwardChanges(to enclosingPublisher: ObservableObjectPublisher) {
        subscription = value.objectWillChange.sink { [weak enclosingPublisher] _ in
            enclosingPublisher?.send()
        }
    }
}
