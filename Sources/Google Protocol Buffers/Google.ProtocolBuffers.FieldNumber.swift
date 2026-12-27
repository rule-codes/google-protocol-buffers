public import Google

extension Google.ProtocolBuffers {

    public struct FieldNumber: Sendable, Hashable {

        public let value: UInt32

        public init?(exactly value: UInt32) {
            guard 1...0x1fff_ffff ~= value else { return nil }
            self.value = value
        }
    }
}

extension Google.ProtocolBuffers.FieldNumber {

    public static let maximum: Self = 0x1fff_ffff

    static let extensions: ClosedRange<Self> = 1_000...0x1fff_ffff

    static let reserved: ClosedRange<Self> = 19_000...19_999
}

extension Google.ProtocolBuffers.FieldNumber: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.value < rhs.value }
}

extension Google.ProtocolBuffers.FieldNumber: ExpressibleByIntegerLiteral {

    public init(integerLiteral value: UInt32) {
        guard let number = Self(exactly: value) else {
            preconditionFailure("a field number is 1 to 536870911")
        }
        self = number
    }
}
