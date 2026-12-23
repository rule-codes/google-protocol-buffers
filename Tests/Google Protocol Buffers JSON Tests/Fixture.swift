import Google_Protocol_Buffers_JSON

enum Fixture {
    typealias Schema = Google.ProtocolBuffers.Schema
    typealias Message = Google.ProtocolBuffers.Message
    typealias Field = Google.ProtocolBuffers.Schema.Field
    typealias Options = Google.ProtocolBuffers.JSON.Options

    static let color = Schema.Enum(
        name: "t.Color",
        type: .open,
        values: [
            Schema.Enum.Value("UNKNOWN", 0),
            Schema.Enum.Value("FOO_BAR", 1),
            Schema.Enum.Value("OLD_NAME", 2),
            Schema.Enum.Value("NEW_NAME", 2),
        ]
    )

    static let closed = Schema.Enum(name: "t.Closed", type: .closed, values: [Schema.Enum.Value("A", 1)])

    static func schema() throws -> Schema {
        let wellKnown = Schema.wellKnown
        let nullValue = wellKnown.enums["google.protobuf.NullValue"].map { [$0] } ?? []
        let messages = Array(wellKnown.messages.values)
        let scalars = [
            Field("int32", 1, .int32),
            Field("fixed32", 2, .fixed32),
            Field("uint32", 3, .uint32),
            Field("int64", 4, .int64),
            Field("fixed64", 5, .fixed64),
            Field("uint64", 6, .uint64),
            Field("sint32", 7, .sint32),
            Field("sint64", 8, .sint64),
            Field("sfixed32", 9, .sfixed32),
            Field("sfixed64", 10, .sfixed64),
            Field("float_value", 11, .float),
            Field("double_value", 12, .double),
            Field("bool_value", 13, .bool),
            Field("string_value", 14, .string),
            Field("bytes_value", 15, .bytes),
        ]
        let shapes = [
            Field("foo_bar", 1, .int32),
            Field("g", 2, .string),
            Field("renamed", 3, .int32, jsonName: "@other"),
            Field("color", 4, .enum(color)),
            Field("colors", 5, .enum(color), .repeated(.packed)),
            Field("counts", 6, .int32, .map(key: .string)),
            Field("by_id", 7, .message("t.Child"), .map(key: .int64)),
            Field("flags", 8, .string, .map(key: .bool)),
            Field("numbers", 9, .int32, .repeated(.packed)),
            Field("child", 10, .message("t.Child")),
            Field("children", 11, .message("t.Child"), .repeated(.expanded)),
            Field("text", 12, .string, oneof: "choice"),
            Field("number", 13, .int32, oneof: "choice"),
            Field("implicit", 14, .int32, .singular(.implicit)),
            Field("closed", 15, .enum(closed)),
            Field("nothing", 16, .enum(nullValue[0])),
            Field("when", 17, .message("google.protobuf.Timestamp")),
            Field("elapsed", 18, .message("google.protobuf.Duration")),
            Field("mask", 19, .message("google.protobuf.FieldMask")),
            Field("payload", 20, .message("google.protobuf.Any")),
            Field("object", 21, .message("google.protobuf.Struct")),
            Field("anything", 22, .message("google.protobuf.Value")),
            Field("list", 23, .message("google.protobuf.ListValue")),
            Field("wrapped", 24, .message("google.protobuf.Int64Value")),
            Field("empty", 25, .message("google.protobuf.Empty")),
        ]
        return try Schema(
            messages: messages + [
                Schema.Message(name: "t.Scalars", fields: scalars),
                Schema.Message(name: "t.Shapes", fields: shapes, extensionRanges: [100...199]),
                Schema.Message(name: "t.Child", fields: [Field("x", 1, .int32), Field("y", 2, .string)]),
                Schema.Message(name: "t.Required", fields: [Field("id", 1, .int32, .singular(.legacyRequired))]),
            ],
            enums: nullValue + [color, closed],
            extensions: [Schema.Extension(of: "t.Shapes", Field("t.extra", 100, .int32))]
        )
    }

    static func read(_ json: String, _ name: String = "t.Shapes", _ options: Options = Options()) throws -> Message {
        try Message(decodingJSON: json.utf8.map { Byte(bitPattern: $0) }, as: name, in: schema(), options: options)
    }

    static func write(_ message: Message, _ options: Options = Options()) throws -> String {
        try String(decoding: message.jsonBytes(in: schema(), options: options).map(\.bitPattern), as: UTF8.self)
    }

    static func again(_ json: String, _ name: String = "t.Shapes", _ options: Options = Options()) throws -> String {
        try write(read(json, name, options), options)
    }

    static func reason(_ json: String, _ name: String = "t.Shapes") -> Google.ProtocolBuffers.JSON.Error.Reason? {
        do {
            _ = try read(json, name)
            return nil
        } catch let error as Google.ProtocolBuffers.JSON.Error {
            return error.reason
        } catch {
            return nil
        }
    }
}
