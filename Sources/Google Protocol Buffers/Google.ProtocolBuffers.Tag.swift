public import Google

extension Google.ProtocolBuffers {

    public struct Tag: Sendable, Hashable {

        public var number: Google.ProtocolBuffers.FieldNumber

        public var wireType: Google.ProtocolBuffers.WireType

        public init(_ number: Google.ProtocolBuffers.FieldNumber, _ wireType: Google.ProtocolBuffers.WireType) {
            self.number = number
            self.wireType = wireType
        }
    }
}

extension Google.ProtocolBuffers.Tag {

    public init?(encoded: UInt32) {
        guard
            let number = Google.ProtocolBuffers.FieldNumber(exactly: encoded >> 3),
            let wireType = Google.ProtocolBuffers.WireType(rawValue: UInt8(encoded & 7))
        else { return nil }
        self.init(number, wireType)
    }

    public var encoded: UInt32 { number.value << 3 | UInt32(wireType.rawValue) }
}
