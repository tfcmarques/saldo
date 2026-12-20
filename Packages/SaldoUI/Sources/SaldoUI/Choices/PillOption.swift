import SwiftUI

/// One choice of a `PillPicker`, `SegmentedPicker` or `InlineSelect`.
public struct PillOption<Value: Hashable> {
    public let value: Value
    public let label: String
    public var systemImage: String?

    public init(value: Value, label: String, systemImage: String? = nil) {
        self.value = value
        self.label = label
        self.systemImage = systemImage
    }
}
