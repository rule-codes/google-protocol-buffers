internal import Byte
public import Google

extension Google.ProtocolBuffers.Schema.Field {

    public enum Kind: Sendable, Hashable {

        case double

        case float

        case int32

        case int64

        case uint32

        case uint64

        case sint32

        case sint64

        case fixed32

        case fixed64

        case sfixed32

        case sfixed64

        case bool

        case string(Google.ProtocolBuffers.Features.Utf8Validation)

        case bytes

        case message(String, Google.ProtocolBuffers.Features.MessageEncoding)

        case `enum`(Google.ProtocolBuffers.Schema.Enum)
    }
}

extension Google.ProtocolBuffers.Schema.Field.Kind {

    public static let string: Self = .string(.verify)

    public static func message(_ name: String) -> Self { .message(name, .lengthPrefixed) }

    public var wireType: Google.ProtocolBuffers.WireType {
        switch self {
        case .int32, .int64, .uint32, .uint64, .sint32, .sint64, .bool, .enum: .varint
        case .fixed64, .sfixed64, .double: .i64
        case .fixed32, .sfixed32, .float: .i32
        case .string, .bytes, .message(_, .lengthPrefixed): .len
        case .message(_, .delimited): .sgroup
        }
    }

    public var isPackable: Bool {
        switch wireType {
        case .varint, .i64, .i32: true
        case .len, .sgroup, .egroup: false
        }
    }

    package var group: String? {
        guard case .message(let name, .delimited) = self else { return nil }
        return name.split(separator: ".").suffix(1).joined()
    }

    var isMapKey: Bool {
        switch self {
        case .double, .float, .bytes, .message, .enum: false
        default: true
        }
    }

    package var zero: Google.ProtocolBuffers.Message.Value? {
        switch self {
        case .double: .double(0)
        case .float: .float(0)
        case .int32, .sint32, .sfixed32: .int32(0)
        case .int64, .sint64, .sfixed64: .int64(0)
        case .uint32, .fixed32: .uint32(0)
        case .uint64, .fixed64: .uint64(0)
        case .bool: .bool(false)
        case .string: .string("")
        case .bytes: .bytes([])
        case .enum(let type): .enum(type.values.first?.number ?? 0)
        case .message: nil
        }
    }

    func accepts(_ value: Google.ProtocolBuffers.Message.Value) -> Bool {
        switch (self, value) {
        case (.message(let name, _), .message(let message)):
            message.type.name == name

        case (.enum(let type), .enum(let number)):
            type.holds(number)

        default:
            payload(of: value) != nil
        }
    }

    func payload(of value: Google.ProtocolBuffers.Message.Value) -> Google.ProtocolBuffers.Record.Payload? {
        switch (self, value) {
        case (.double, .double(let value)): .i64(value.bitPattern)
        case (.float, .float(let value)): .i32(value.bitPattern)
        case (.int32, .int32(let value)), (.enum, .enum(let value)): .varint(Google.ProtocolBuffers.Varint(value))
        case (.int64, .int64(let value)): .varint(Google.ProtocolBuffers.Varint(value))
        case (.uint32, .uint32(let value)): .varint(Google.ProtocolBuffers.Varint(value))
        case (.uint64, .uint64(let value)): .varint(Google.ProtocolBuffers.Varint(value))
        case (.sint32, .int32(let value)): .varint(Google.ProtocolBuffers.Varint(zigZag: value))
        case (.sint64, .int64(let value)): .varint(Google.ProtocolBuffers.Varint(zigZag: value))
        case (.fixed32, .uint32(let value)): .i32(value)
        case (.fixed64, .uint64(let value)): .i64(value)
        case (.sfixed32, .int32(let value)): .i32(UInt32(bitPattern: value))
        case (.sfixed64, .int64(let value)): .i64(UInt64(bitPattern: value))
        case (.bool, .bool(let value)): .varint(Google.ProtocolBuffers.Varint(UInt32(value ? 1 : 0)))
        case (.string, .string(let value)): .len([Byte](utf8: value))
        case (.bytes, .bytes(let value)): .len(value)
        default: nil
        }
    }

    func value(of payload: Google.ProtocolBuffers.Record.Payload, field: String) throws(Google.ProtocolBuffers.Error) -> Google.ProtocolBuffers.Message.Value? {
        switch (self, payload) {
        case (.double, .i64(let bits)): return .double(Double(bitPattern: bits))
        case (.float, .i32(let bits)): return .float(Float(bitPattern: bits))
        case (.int32, .varint(let varint)): return .int32(varint.int32)
        case (.int64, .varint(let varint)): return .int64(varint.int64)
        case (.uint32, .varint(let varint)): return .uint32(varint.uint32)
        case (.uint64, .varint(let varint)): return .uint64(varint.uint64)
        case (.sint32, .varint(let varint)): return .int32(varint.sint32)
        case (.sint64, .varint(let varint)): return .int64(varint.sint64)
        case (.fixed32, .i32(let bits)): return .uint32(bits)
        case (.fixed64, .i64(let bits)): return .uint64(bits)
        case (.sfixed32, .i32(let bits)): return .int32(Int32(bitPattern: bits))
        case (.sfixed64, .i64(let bits)): return .int64(Int64(bitPattern: bits))
        case (.bool, .varint(let varint)): return .bool(varint.bool)
        case (.bytes, .len(let bytes)): return .bytes(bytes)

        case (.enum(let type), .varint(let varint)) where type.holds(varint.int32):
            return .enum(varint.int32)

        case (.string(let validation), .len(let bytes)):
            if let string = String(validating: bytes.lazy.map(\.bitPattern), as: UTF8.self) { return .string(string) }
            guard validation == .none else { throw .utf8(field: field) }
            return nil

        default: return nil
        }
    }
}
