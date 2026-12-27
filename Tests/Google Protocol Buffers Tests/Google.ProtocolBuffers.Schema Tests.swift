import Google_Protocol_Buffers
import Google_Protocol_Buffers_Text_Format
import Testing

@Suite
struct `Google.ProtocolBuffers.Schema Tests` {}

extension `Google.ProtocolBuffers.Schema Tests` {
    typealias Schema = Google.ProtocolBuffers.Schema
    typealias Field = Google.ProtocolBuffers.Schema.Field

    static func error(_ fields: [Field], enums: [Schema.Enum] = []) -> Schema.Error? {
        #expect(throws: Schema.Error.self) {
            try Schema(messages: [Schema.Message(name: "M", fields: fields)], enums: enums)
        }
    }

    @Test
    func `descriptor messages are read from the wire`() throws {
        let schema = try Fixture.schema()
        let all = try #require(schema.messages["t.All"])
        #expect(all.field("i32") == Field("i32", 3, .int32))
        #expect(all.field("group")?.kind == .message("t.All", .delimited))
        #expect(all.field("child")?.kind == .message("t.All", .lengthPrefixed))
        #expect(all.field("packed")?.cardinality == .repeated(.packed))
        #expect(all.field("expanded")?.cardinality == .repeated(.expanded))
        #expect(all.field("names")?.cardinality == .repeated(.expanded))
        #expect(all.field("map") == Field("map", 22, .message("t.All"), .map(key: .string)))
        #expect(all.field("implicit")?.cardinality == .singular(.implicit))
        #expect(all.field("loose")?.kind == .string(.none))
        #expect(all.field("escaped")?.defaultValue == .bytes(Fixture.bytes("610a225c01ff")))
        #expect(all.field("infinite")?.defaultValue == .double(-.infinity))
        #expect(all.field("second")?.defaultValue == .enum(2))
        #expect(all.oneof("choice").map(\.name) == ["text", "count", "nested"])
        #expect(all.extensionRanges == [100...199])
        #expect(all.extensions.map(\.name) == ["t.extra", "t.more"])
        #expect(schema.enums["t.Open"]?.type == .open)
        #expect(schema.enums["t.Closed"]?.type == .closed)
        #expect(schema.messages["t.All.MapEntry"] == nil)
    }

    @Test
    func `proto2 and proto3 files are read as their editions`() throws {
        let schema = try Fixture.schema()
        let old = try #require(schema.messages["old.M"])
        #expect(old.field("a")?.cardinality == .singular(.legacyRequired))
        #expect(old.field("r")?.cardinality == .repeated(.expanded))
        #expect(old.field("p")?.cardinality == .repeated(.packed))
        #expect(old.field("s")?.kind == .string(.none))
        #expect(old.field("g")?.kind == .message("old.M.G", .delimited))
        #expect(schema.enums["old.M.E"]?.type == .closed)
        let three = try #require(schema.messages["three.M"])
        #expect(three.field("a")?.cardinality == .singular(.implicit))
        #expect(three.field("b") == Field("b", 2, .int32))
        #expect(three.field("r")?.cardinality == .repeated(.packed))
        #expect(three.field("m")?.cardinality == .singular(.explicit))
        #expect(schema.enums["three.M.E"]?.type == .open)
    }

    @Test
    func `the descriptor schema and the well-known types are what their files say`() throws {
        #expect(try Schema(decoding: Fixture.bytes(Fixture.descriptor)) == .descriptor)
        #expect(try Schema(decoding: Fixture.bytes(Fixture.wellKnown)) == .wellKnown)
    }

    @Test(
        arguments: [
            ("TYPE_FLOAT", "1.5", Google.ProtocolBuffers.Message.Value.float(1.5)),
            ("TYPE_INT64", "-9223372036854775808", .int64(.min)),
            ("TYPE_UINT32", "4294967295", .uint32(.max)),
            ("TYPE_UINT64", "18446744073709551615", .uint64(.max)),
        ]
    )
    func `the text of a number's default is read as its kind`(type: String, text: String, value: Google.ProtocolBuffers.Message.Value) throws {
        let set = try Google.ProtocolBuffers.Message(
            text: #"file { name: "a" message_type { name: "M" field { name: "a" number: 1 label: LABEL_OPTIONAL type: \#(type) default_value: "\#(text)" } } }"#,
            as: "google.protobuf.FileDescriptorSet",
            in: .descriptor
        )
        #expect(try Schema(decoding: set.bytes()).messages["M"]?.field("a")?.defaultValue == value)
    }

    @Test
    func `a schema that contradicts itself is refused`() {
        #expect(Self.error([Field("a", 1, .int32), Field("a", 2, .int32)]) == .duplicate(name: "M.a"))
        #expect(Self.error([Field("a", 1, .int32), Field("b", 1, .int32)]) == .number(field: "b"))
        #expect(Self.error([Field("a", 19_500, .int32)]) == .number(field: "a"))
        #expect(Self.error([Field("a", 1, .message("N"))]) == .unresolved(name: "N"))
        #expect(Self.error([Field("a", 1, .int32, .map(key: .double))]) == .mapKey(field: "a"))
        #expect(Self.error([Field("a", 1, .message("M", .delimited), .map(key: .bool))]) == .mapValue(field: "a"))
        #expect(Self.error([Field("a", 1, .int32, .repeated(.packed), oneof: "o")]) == .oneof(field: "a"))
        #expect(Self.error([Field("a", 1, .int32, default: .bool(true))]) == .defaultValue(field: "a"))
        let open = Schema.Enum(name: "E", type: .open, values: [Schema.Enum.Value("ONE", 1)])
        #expect(Self.error([], enums: [open]) == .enumValues(name: "E"))
    }

    @Test
    func `an extension stands in a range of its message`() throws {
        let message = Schema.Message(name: "M", fields: [], extensionRanges: [10...20])
        let schema = try Schema(messages: [message], extensions: [Schema.Extension(of: "M", Field("p.x", 10, .bool))])
        var held = try Google.ProtocolBuffers.Message("M", in: schema)
        try held.set(.bool(true), at: 10)
        #expect(try Fixture.hex(held.bytes()) == "5001")
        #expect(throws: Schema.Error.number(field: "p.x")) {
            try Schema(messages: [message], extensions: [Schema.Extension(of: "M", Field("p.x", 21, .bool))])
        }
        #expect(throws: Schema.Error.unresolved(name: "N")) {
            try Schema(messages: [message], extensions: [Schema.Extension(of: "N", Field("p.x", 10, .bool))])
        }
    }

    @Test
    func `a descriptor set that is not understood is refused`() {
        #expect(throws: Schema.Error.wire(.truncated(offset: 1))) { try Schema(decoding: Fixture.bytes("0a05")) }
        #expect(throws: Schema.Error.edition(file: "a")) { try Schema(decoding: Fixture.bytes("0a060a0161620178")) }
        #expect(throws: Schema.Error.messageSet(name: "M")) {
            try Schema(decoding: Fixture.bytes("0a0922070a014d3a020801"))
        }
    }

    @Test(arguments: [("foo_bar", "fooBar"), ("foo__bar_", "fooBar"), ("foo_1", "foo1"), ("_foo", "Foo"), ("FooBar", "FooBar"), ("", "")])
    func `the JSON name of a declared name`(name: String, json: String) {
        #expect(Google.ProtocolBuffers.Schema.Field.jsonName(for: name) == json)
    }
}
