public import Google

extension Google.ProtocolBuffers {

    public struct Floating: Sendable {

        public var value: Double

        public init(_ value: Double) {
            self.value = value
        }
    }
}

extension Google.ProtocolBuffers.Floating: Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.value == rhs.value || lhs.value.isNaN && rhs.value.isNaN
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(value.isNaN ? Double.nan : value)
    }
}

extension Google.ProtocolBuffers.Floating: ExpressibleByFloatLiteral {

    public init(floatLiteral value: Double) {
        self.init(value)
    }
}

extension Google.ProtocolBuffers.Floating: ExpressibleByIntegerLiteral {

    public init(integerLiteral value: Int) {
        self.init(Double(value))
    }
}
