public import Google

extension Google.ProtocolBuffers {

    public struct Varint: Sendable, Hashable {

        public let uint64: UInt64

        public init(_ value: UInt64) {
            self.uint64 = value
        }
    }
}

extension Google.ProtocolBuffers.Varint {

    public init(_ value: UInt32) {
        self.init(UInt64(value))
    }

    public init(_ value: Int64) {
        self.init(UInt64(bitPattern: value))
    }

    public init(_ value: Int32) {
        self.init(Int64(value))
    }

    public init(zigZag value: Int64) {
        self.init(value << 1 ^ value >> 63)
    }

    public init(zigZag value: Int32) {
        self.init(UInt32(bitPattern: value << 1 ^ value >> 31))
    }
}

extension Google.ProtocolBuffers.Varint {

    public var uint32: UInt32 { UInt32(truncatingIfNeeded: uint64) }

    public var int64: Int64 { Int64(bitPattern: uint64) }

    public var int32: Int32 { Int32(truncatingIfNeeded: uint64) }

    public var sint64: Int64 { Int64(bitPattern: uint64 >> 1 ^ (0 &- (uint64 & 1))) }

    public var sint32: Int32 { Int32(bitPattern: uint32 >> 1 ^ (0 &- (uint32 & 1))) }

    public var bool: Bool { uint64 != 0 }

    public var count: Int { (70 - (uint64 | 1).leadingZeroBitCount) / 7 }
}
