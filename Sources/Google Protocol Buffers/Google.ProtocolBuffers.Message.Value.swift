public import Byte
public import Google

extension Google.ProtocolBuffers.Message {

    public enum Value: Sendable {

        case double(Double)

        case float(Float)

        case int32(Int32)

        case int64(Int64)

        case uint32(UInt32)

        case uint64(UInt64)

        case bool(Bool)

        case string(String)

        case bytes([Byte])

        case `enum`(Int32)

        case message(Google.ProtocolBuffers.Message)
    }
}

extension Google.ProtocolBuffers.Message.Value {

    public var message: Google.ProtocolBuffers.Message? {
        guard case .message(let message) = self else { return nil }
        return message
    }
}

extension Google.ProtocolBuffers.Message.Value: Equatable {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        switch (lhs, rhs) {
        case (.double(let left), .double(let right)): left.bitPattern == right.bitPattern
        case (.float(let left), .float(let right)): left.bitPattern == right.bitPattern
        case (.int32(let left), .int32(let right)): left == right
        case (.int64(let left), .int64(let right)): left == right
        case (.uint32(let left), .uint32(let right)): left == right
        case (.uint64(let left), .uint64(let right)): left == right
        case (.bool(let left), .bool(let right)): left == right
        case (.string(let left), .string(let right)): left.utf8.elementsEqual(right.utf8)
        case (.bytes(let left), .bytes(let right)): left == right
        case (.enum(let left), .enum(let right)): left == right
        case (.message(let left), .message(let right)): left == right
        default: false
        }
    }
}

extension Google.ProtocolBuffers.Message.Value: Swift.Hashable {

    public func hash(into hasher: inout Hasher) {
        switch self {
        case .double(let value): hasher.combine(value.bitPattern)
        case .float(let value): hasher.combine(value.bitPattern)
        case .int32(let value), .enum(let value): hasher.combine(value)
        case .int64(let value): hasher.combine(value)
        case .uint32(let value): hasher.combine(value)
        case .uint64(let value): hasher.combine(value)
        case .bool(let value): hasher.combine(value)
        case .string(let value): hasher.combine(value)
        case .bytes(let value): hasher.combine(value)
        case .message(let value): hasher.combine(value)
        }
    }
}
