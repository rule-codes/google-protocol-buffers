public import Google

extension Google.ProtocolBuffers {

    public enum Value: Sendable, Hashable {

        case null

        case number(Double)

        case string(String)

        case bool(Bool)

        case `struct`(Google.ProtocolBuffers.Struct)

        case list(Google.ProtocolBuffers.ListValue)
    }
}

extension Google.ProtocolBuffers.Value: Google.ProtocolBuffers.WellKnown {

    public static let type = Google.ProtocolBuffers.Schema.Message(
        name: "google.protobuf.Value",
        fields: [
            Google.ProtocolBuffers.Schema.Field("null_value", 1, .enum(Google.ProtocolBuffers.Schema.nullValue), oneof: "kind"),
            Google.ProtocolBuffers.Schema.Field("number_value", 2, .double, oneof: "kind"),
            Google.ProtocolBuffers.Schema.Field("string_value", 3, .string, oneof: "kind"),
            Google.ProtocolBuffers.Schema.Field("bool_value", 4, .bool, oneof: "kind"),
            Google.ProtocolBuffers.Schema.Field("struct_value", 5, .message("google.protobuf.Struct"), oneof: "kind"),
            Google.ProtocolBuffers.Schema.Field("list_value", 6, .message("google.protobuf.ListValue"), oneof: "kind"),
        ]
    )

    public init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        try message.check(Self.type)
        if let number = message.singular(2), case .double(let value) = number {
            self = .number(value)
        } else if let value = message.string(3) {
            self = .string(value)
        } else if let value = message.bool(4) {
            self = .bool(value)
        } else if let value = message.message(5) {
            self = .struct(try Google.ProtocolBuffers.Struct(value))
        } else if let value = message.message(6) {
            self = .list(try Google.ProtocolBuffers.ListValue(value))
        } else if message.has(1) {
            self = .null
        } else {
            throw .value(type: Self.type.name)
        }
    }

    public var message: Google.ProtocolBuffers.Message {
        var message = Google.ProtocolBuffers.Message(type: Self.type)
        switch self {
        case .null: message.put(.enum(0), at: 1)
        case .number(let value): message.put(.double(value), at: 2)
        case .string(let value): message.put(.string(value), at: 3)
        case .bool(let value): message.put(.bool(value), at: 4)
        case .struct(let value): message.put(.message(value.message), at: 5)
        case .list(let value): message.put(.message(value.message), at: 6)
        }
        return message
    }
}
