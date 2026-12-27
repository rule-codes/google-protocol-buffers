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

    static func described(_ file: String) throws -> Schema {
        let set = try Google.ProtocolBuffers.Message(text: "file { \(file) }", as: "google.protobuf.FileDescriptorSet", in: .descriptor)
        return try Schema(set)
    }

    static func described(field: String, beside: String = "", in file: String = "") throws -> Field? {
        try described("\(file) message_type { name: 'M' field { name: 'a' number: 1 \(field) } \(beside) }").messages["M"]?.field("a")
    }

    static func refusal(_ file: String) -> Schema.Error? {
        #expect(throws: Schema.Error.self) { try described(file) }
    }

    static func refusal(field: String, beside: String = "") -> Schema.Error? {
        #expect(throws: Schema.Error.self) { try described(field: field, beside: beside) }
    }

    @Test
    func `only a file descriptor set is read as a schema`() throws {
        let duration = try Google.ProtocolBuffers.Message("google.protobuf.Duration", in: .wellKnown)
        #expect(throws: Schema.Error.unresolved(name: "google.protobuf.Duration")) { try Schema(duration) }
    }

    @Test
    func `a package stands before the names of its file, and a file without one has none`() throws {
        let types = "message_type { name: 'M' nested_type { name: 'N' } } enum_type { name: 'E' value { name: 'A' number: 0 } }"
        #expect(try Set(Self.described(types).messages.keys) == ["M", "M.N"])
        #expect(try Set(Self.described("package: 'p' " + types).messages.keys) == ["p.M", "p.M.N"])
        #expect(try Array(Self.described("package: 'p' " + types).enums.keys) == ["p.E"])
    }

    @Test
    func `an extension range is one field number or more`() throws {
        #expect(try Self.described("message_type { name: 'M' extension_range { start: 5 end: 6 } }").messages["M"]?.extensionRanges == [5...5])
        for range in ["start: 5 end: 5", "start: 0 end: 5", "end: 5", "start: 5", "start: 5 end: -2147483648"] {
            #expect(Self.refusal("message_type { name: 'M' extension_range { \(range) } }") == .number(field: "M"))
        }
    }

    @Test
    func `a field descriptor that names nothing real is refused`() {
        #expect(Self.refusal("message_type { name: 'M' field { name: 'a' type: TYPE_INT32 } }") == .number(field: "a"))
        #expect(Self.refusal(field: "type: TYPE_INT32 oneof_index: 1", beside: "oneof_decl { name: 'o' }") == .oneof(field: "a"))
        #expect(Self.refusal(field: "type: TYPE_INT32 oneof_index: -1", beside: "oneof_decl { name: 'o' }") == .oneof(field: "a"))
        #expect(Self.refusal(field: "type: TYPE_ENUM type_name: '.E'") == .unresolved(name: "E"))
        #expect(Self.refusal(field: "") == .unresolved(name: "a"))
        #expect(Self.refusal(field: "type_name: '.N'") == .unresolved(name: "N"))
        #expect(Self.refusal("extension { name: 'x' number: 1 type: TYPE_BOOL }") == .unresolved(name: ""))
    }

    @Test
    func `a field of a oneof is read by its index`() throws {
        let field = try Self.described(field: "type: TYPE_INT32 oneof_index: 1", beside: "oneof_decl { name: 'o' } oneof_decl { name: 'p' }")
        #expect(field?.oneof == "p")
    }

    @Test
    func `a type name without a type is an enum where one has that name, else a message`() throws {
        let values = "enum_type { name: 'E' value { name: 'A' number: 1 } }"
        #expect(try Self.described(field: "type_name: '.E'", in: values)?.kind == .enum(.init(name: "E", type: .closed, values: [.init("A", 1)])))
        #expect(try Self.described(field: "type_name: '.M'")?.kind == .message("M"))
    }

    @Test
    func `packed is what the field's options say`() throws {
        let field = "label: LABEL_REPEATED type: TYPE_INT32"
        #expect(try Self.described(field: field, in: "syntax: 'proto3'")?.cardinality == .repeated(.packed))
        #expect(try Self.described(field: field + " options { packed: false }", in: "syntax: 'proto3'")?.cardinality == .repeated(.expanded))
        #expect(try Self.described(field: field + " options { packed: true }")?.cardinality == .repeated(.packed))
    }

    @Test
    func `a map entry has a key and a value`() {
        func map(_ fields: String) -> Schema.Error? {
            Self.refusal(
                field: "label: LABEL_REPEATED type: TYPE_MESSAGE type_name: '.M.E'",
                beside: "nested_type { name: 'E' \(fields) options { map_entry: true } }"
            )
        }
        #expect(map("field { name: 'value' number: 2 type: TYPE_INT32 }") == .mapKey(field: "a"))
        #expect(map("field { name: 'key' number: 1 type: TYPE_INT32 }") == .mapValue(field: "a"))
    }

    @Test
    func `a default is text of the field's kind`() throws {
        #expect(try Self.described(field: "type: TYPE_STRING default_value: 'a\\\\n'")?.defaultValue == .string("a\\n"))
        #expect(Self.refusal(field: "type: TYPE_INT32 default_value: 'x'") == .defaultValue(field: "a"))
        #expect(Self.refusal(field: "type: TYPE_MESSAGE type_name: 'M' default_value: 'x'") == .defaultValue(field: "a"))
        #expect(Self.refusal(field: "type: TYPE_BYTES default_value: '\\\\'") == .defaultValue(field: "a"))
        #expect(Self.refusal(field: "type: TYPE_BYTES default_value: '\\\\q'") == .defaultValue(field: "a"))
    }

    @Test
    func `a name is used once and an enum's values have names of their own`() {
        let message = Schema.Message(name: "M", fields: [])
        #expect(throws: Schema.Error.duplicate(name: "M")) { try Schema(messages: [message, message]) }
        let same = Schema.Enum(name: "M", type: .open, values: [.init("A", 0)])
        #expect(throws: Schema.Error.duplicate(name: "M")) { try Schema(messages: [message], enums: [same]) }
        let twice = Schema.Enum(name: "E", type: .open, values: [.init("A", 0), .init("A", 1)])
        #expect(throws: Schema.Error.enumValues(name: "E")) { try Schema(messages: [], enums: [twice]) }
    }

    @Test
    func `a field stands outside the extension ranges, and an extension is unique and in no oneof`() {
        let inside = Schema.Message(name: "M", fields: [Field("a", 10, .int32)], extensionRanges: [10...20])
        #expect(throws: Schema.Error.number(field: "a")) { try Schema(messages: [inside]) }
        let open = Schema.Message(name: "M", fields: [], extensionRanges: [10...20])
        #expect(throws: Schema.Error.duplicate(name: "x")) {
            try Schema(messages: [open], extensions: [.init(of: "M", Field("x", 10, .bool)), .init(of: "M", Field("x", 11, .bool))])
        }
        #expect(throws: Schema.Error.oneof(field: "x")) {
            try Schema(messages: [open], extensions: [.init(of: "M", Field("x", 10, .bool, oneof: "o"))])
        }
    }

    @Test
    func `features are inherited from the file, the message, the oneof and the enum, and the closest one holds`() throws {
        let edition = "syntax: 'editions' edition: EDITION_2023"
        let implicit = "features { field_presence: IMPLICIT }"
        let explicit = "features { field_presence: EXPLICIT }"
        func field(file: String = "", message: String = "", field: String = "") throws -> Field.Cardinality? {
            try Self.described(
                field: "type: TYPE_INT32 options { \(field) }",
                beside: "options { \(message) }",
                in: "\(edition) options { \(file) }"
            )?.cardinality
        }
        #expect(try field() == .singular(.explicit))
        #expect(try field(file: implicit) == .singular(.implicit))
        #expect(try field(message: implicit) == .singular(.implicit))
        #expect(try field(field: implicit) == .singular(.implicit))
        #expect(try field(file: implicit, message: explicit) == .singular(.explicit))
        #expect(try field(message: implicit, field: explicit) == .singular(.explicit))
        let text = try Self.described(
            field: "type: TYPE_STRING oneof_index: 0",
            beside: "oneof_decl { name: 'o' options { features { utf8_validation: NONE } } }",
            in: edition
        )
        #expect(text?.kind == .string(.none))
        let closed = try Self.described("\(edition) enum_type { name: 'E' value { name: 'A' number: 1 } options { features { enum_type: CLOSED } } }")
        #expect(closed.enums["E"]?.type == .closed)
    }

    @Test
    func `the value of a map entry keeps its own features`() throws {
        let field = try Self.described(
            field: "label: LABEL_REPEATED type: TYPE_MESSAGE type_name: '.M.E'",
            beside: """
                nested_type {
                  name: 'E' options { map_entry: true }
                  field { name: 'key' number: 1 type: TYPE_STRING }
                  field { name: 'value' number: 2 type: TYPE_STRING options { features { utf8_validation: NONE } } }
                }
                """,
            in: "syntax: 'editions' edition: EDITION_2023"
        )
        #expect(field == Field("a", 1, .string(.none), .map(key: .string)))
    }

    @Test
    func `an extension is named by the file or the message it stands in and has no JSON name of its own`() throws {
        let schema = try Self.described(
            """
            package: 'p'
            message_type {
              name: 'M' extension_range { start: 10 end: 21 }
              extension { name: 'x' number: 10 type: TYPE_BOOL extendee: '.p.M' json_name: 'other' }
            }
            extension { name: 'y' number: 20 type: TYPE_BOOL extendee: '.p.M' }
            """
        )
        #expect(schema.messages["p.M"]?.extensions == [Field("p.M.x", 10, .bool), Field("p.y", 20, .bool)])
    }
}
