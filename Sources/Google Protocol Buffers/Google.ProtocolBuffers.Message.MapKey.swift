public import Google

extension Google.ProtocolBuffers.Message {

    public enum MapKey: Sendable {

        case int32(Int32)

        case int64(Int64)

        case uint32(UInt32)

        case uint64(UInt64)

        case bool(Bool)

        case string(String)
    }
}

extension Google.ProtocolBuffers.Message.MapKey {

    package init?(_ value: Google.ProtocolBuffers.Message.Value) {
        switch value {
        case .int32(let value): self = .int32(value)
        case .int64(let value): self = .int64(value)
        case .uint32(let value): self = .uint32(value)
        case .uint64(let value): self = .uint64(value)
        case .bool(let value): self = .bool(value)
        case .string(let value): self = .string(value)
        default: return nil
        }
    }

    public var value: Google.ProtocolBuffers.Message.Value {
        switch self {
        case .int32(let value): .int32(value)
        case .int64(let value): .int64(value)
        case .uint32(let value): .uint32(value)
        case .uint64(let value): .uint64(value)
        case .bool(let value): .bool(value)
        case .string(let value): .string(value)
        }
    }

    private var rank: UInt8 {
        switch self {
        case .int32: 0
        case .int64: 1
        case .uint32: 2
        case .uint64: 3
        case .bool: 4
        case .string: 5
        }
    }
}

extension Google.ProtocolBuffers.Message.MapKey: Swift.Hashable {

    public static func == (lhs: Self, rhs: Self) -> Bool { lhs.value == rhs.value }

    public func hash(into hasher: inout Hasher) { hasher.combine(value) }
}

extension Google.ProtocolBuffers.Message.MapKey: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.int32(let left), .int32(let right)): left < right
        case (.int64(let left), .int64(let right)): left < right
        case (.uint32(let left), .uint32(let right)): left < right
        case (.uint64(let left), .uint64(let right)): left < right
        case (.bool(let left), .bool(let right)): !left && right
        case (.string(let left), .string(let right)): left.utf8.lexicographicallyPrecedes(right.utf8)
        default: lhs.rank < rhs.rank
        }
    }
}
