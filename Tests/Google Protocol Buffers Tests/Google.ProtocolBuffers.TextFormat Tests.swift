import Google_Protocol_Buffers
import Google_Protocol_Buffers_Text_Format
import Testing
import Text

@Suite
struct `Google.ProtocolBuffers.TextFormat Tests` {}

extension `Google.ProtocolBuffers.TextFormat Tests` {
    typealias Schema = Google.ProtocolBuffers.Schema
    typealias Message = Google.ProtocolBuffers.Message
    typealias Field = Google.ProtocolBuffers.Schema.Field
    typealias Reason = Google.ProtocolBuffers.TextFormat.Error.Reason

    static let kind = Google.ProtocolBuffers.Schema.Enum(
        name: "t.Kind",
        type: .closed,
        values: [.init("DOG", 1), .init("LIZARD", 2), .init("true", 3), .init("HOUND", 1)]
    )

    static let open = Google.ProtocolBuffers.Schema.Enum(name: "t.Open", type: .open, values: [.init("ZERO", 0)])

    static func schema() throws -> Schema {
        try Schema(
            messages: [
                Schema.Message(
                    name: "t.M",
                    fields: [
                        Field("i32", 1, .int32),
                        Field("i64", 2, .int64),
                        Field("u32", 3, .uint32),
                        Field("u64", 4, .uint64),
                        Field("f", 5, .float),
                        Field("d", 6, .double),
                        Field("flag", 7, .bool),
                        Field("name", 8, .string),
                        Field("data", 9, .bytes),
                        Field("kind", 10, .enum(Self.kind)),
                        Field("child", 11, .message("t.M")),
                        Field("list", 12, .int32, .repeated(.packed)),
                        Field("children", 13, .message("t.M"), .repeated(.expanded)),
                        Field("map", 14, .int32, .map(key: .string)),
                        Field("first", 15, .string, oneof: "choice"),
                        Field("second", 16, .string, oneof: "choice"),
                        Field("any", 17, .message("google.protobuf.Any")),
                        Field("mygroup", 18, .message("t.M.MyGroup", .delimited)),
                        Field("names", 19, .string, .repeated(.expanded)),
                        Field("tree", 20, .message("t.M"), .map(key: .int32)),
                        Field("open", 21, .enum(Self.open)),
                    ],
                    extensionRanges: [100...200],
                    reservedNames: ["old"]
                ),
                Schema.Message(name: "t.M.MyGroup", fields: [Field("my_value", 1, .int32)]),
                Schema.Message(name: "t.Some", fields: [Field("field1", 1, .string)]),
                Schema.Message(name: "t.Need", fields: [Field("id", 1, .int32, .singular(.legacyRequired))]),
                Google.ProtocolBuffers.`Any`.type,
            ],
            extensions: [
                .init(of: "t.M", Field("com.example.ext", 100, .int32)),
                .init(of: "t.M", Field("com.example.message", 101, .message("t.M"))),
            ]
        )
    }

    static func read(
        _ text: String,
        as name: String = "t.M",
        unknown: Google.ProtocolBuffers.TextFormat.Unknown = .refuse,
        limits: Google.ProtocolBuffers.Limits = .init()
    ) throws -> Message {
        try Message(text: text, as: name, in: try schema(), unknown: unknown, limits: limits)
    }

    static func failure(_ text: String, as name: String = "t.M", limits: Google.ProtocolBuffers.Limits = .init()) -> Reason? {
        do {
            _ = try read(text, as: name, limits: limits)
            return nil
        } catch let error as Google.ProtocolBuffers.TextFormat.Error {
            return error.reason
        } catch {
            return nil
        }
    }

    static func line(_ text: String) throws -> String {
        try read(text).text(in: try schema(), layout: .line)
    }

    @Test
    func `fields, messages in both brackets, lists, separators and comments`() throws {
        let braces = try Self.read("child: { i32: 1 }; list: [1, 2], list: 3 # tail\nchildren [{}, <i32: 2>]")
        let angles = try Self.read("# head\nchild < i32: 1 > list: 1 list: 2 list: [3] children {} children < i32: 2 >")
        #expect(braces == angles)
        #expect(try braces.text(layout: .line) == "child { i32: 1 } list: 1 list: 2 list: 3 children { } children { i32: 2 }")
        #expect(try Self.line("list: [] children []").isEmpty)
        #expect(try Self.line("\t\u{0B}\u{0C}\r\n i32 # a\n : # b\n - # c\n 2") == "i32: -2")
        #expect(Self.failure("i32 1") == .syntax(expected: "':'"))
        #expect(Self.failure("list [1]") == .syntax(expected: "':'"))
        #expect(Self.failure("list: [1,]") == .syntax(expected: "a number"))
        #expect(Self.failure("i32: [1]") == .list(field: "i32"))
        #expect(Self.failure("i32: 1 i32: 2") == .duplicate(field: "i32"))
        #expect(Self.failure("child { i32: 1 >") == .syntax(expected: "an identifier"))
        #expect(Self.failure("child {") == .syntax(expected: "'}'"))
        #expect(Self.failure("absent: 1") == .field(name: "absent"))
        #expect(try Self.line("old: 1 old { x: \"y\" z [<>] } old: [1, 2] i32: 1") == "i32: 1")
    }

    @Test
    func `strings with every escape and joined parts`() throws {
        let data = try Self.read(#"data: "\a\b\f\n\r\t\v\?\\\'\"\0\12\101\x4\x41" 'é\U0001F600\U0010FFFF'"#)
        let expected: [Byte] =
            [7, 8, 12, 10, 13, 9, 11, 63, 92, 39, 34, 0, 10, 65, 4, 65]
            .map { Byte(bitPattern: $0) } + [Byte](utf8: "é😀\u{10FFFF}")
        #expect(data["data"] == .singular(.bytes(expected)))
        #expect(
            try Self.read(#"data: "\1234\x213\5Hello\xFHello\x3world""#)["data"]
                == .singular(.bytes([Byte](utf8: "S4!3\u{05}Hello\u{0F}Hello\u{03}world")))
        )
        #expect(try Self.read("name: \"first\"\"second\"'third''fourth'")["name"] == .singular(.string("firstsecondthirdfourth")))
        #expect(
            try Self.read("name: \"first part\" 'second part'\n # c\n \"third part\"")["name"]
                == .singular(.string("first partsecond partthird part"))
        )
        #expect(try Self.line(#"name: "\303\251\n" data: "\303\251\001""#) == #"name: "é\n" data: "\303\251\001""#)
        #expect(Self.failure(#"name: "\377""#) == .utf8)
        #expect(Self.failure(#"name: "\400""#) == .escape)
        #expect(Self.failure(#"name: "\ud800""#) == .escape)
        #expect(Self.failure(#"name: "\U00110000""#) == .escape)
        #expect(Self.failure(#"name: "\q""#) == .escape)
        #expect(Self.failure(#"name: "\x""#) == .escape)
        #expect(Self.failure("name: \"a\nb\"") == .syntax(expected: "the closing quote"))
        #expect(Self.failure("name: \"\u{0}\"") == .syntax(expected: "a character other than NUL"))
    }

    @Test
    func `integers in all bases`() throws {
        #expect(
            try Self.line("i32: -0x80000000 i64: 017 u32: 0XfF u64: 0xFFFFFFFFFFFFFFFF")
                == "i32: -2147483648 i64: 15 u32: 255 u64: 18446744073709551615"
        )
        #expect(
            try Self.line("i32: 0x7FFFFFFF i64: -0x8000000000000000 u32: 0 u64: 00")
                == "i32: 2147483647 i64: -9223372036854775808 u32: 0 u64: 0"
        )
        #expect(Self.failure("i32: 0x80000000") == .range(field: "i32"))
        #expect(Self.failure("u64: 18446744073709551616") == .range(field: "u64"))
        #expect(Self.failure("u32: -0") == .value(field: "u32"))
        #expect(Self.failure("i32: 1.0") == .value(field: "i32"))
        #expect(Self.failure("i32: 10f") == .value(field: "i32"))
        #expect(Self.failure("i32: 09") == .syntax(expected: "a separator after the number"))
        #expect(Self.failure("i32: 10i64: 2") == .syntax(expected: "a separator after the number"))
        #expect(try Self.line("i32: 10 i64: 20") == "i32: 10 i64: 20")
        #expect(try Self.line("i32: 10,i64: 20") == "i32: 10 i64: 20")
        #expect(try Self.line("i32: 10[com.example.ext]: 20") == "i32: 10 [com.example.ext]: 20")
    }

    @Test(arguments: [
        ("-2.0", -2.0), ("- 2.0", -2.0), ("-\n  # comment\n  2.0", -2.0), ("10", 10), ("10f", 10), ("10F", 10),
        ("1.0f", 1), (".5", 0.5), ("1.", 1), ("1e3", 1000), ("1.5E-2", 0.015), ("inf", .infinity),
        ("-Infinity", -.infinity), ("INF", .infinity), ("1e999", .infinity), ("-1e999", -.infinity),
    ])
    func `floats`(text: String, value: Double) throws {
        #expect(try Self.read("d: \(text)")["d"] == .singular(.double(value)))
        #expect(try Self.read("f: \(text)")["f"] == .singular(.float(Float(value))))
    }

    @Test
    func `floats with nan and the refused forms`() throws {
        guard case .singular(.double(let value)) = try Self.read("d: NaN")["d"] else {
            Issue.record("no double")
            return
        }
        #expect(value.isNaN)
        #expect(try Self.line("d: -nan f: -inf") == "f: -inf d: nan")
        #expect(try Self.line("d: 1e100 f: 0.1") == "f: 0.1 d: 1e+100")
        #expect(try Self.read(try Self.line("d: 1e100 f: 1.5e-7"))["d"] == .singular(.double(1e100)))
        #expect(Self.failure("d: 2 . 0") != nil)
        #expect(Self.failure("d: 0x10") == .value(field: "d"))
        #expect(Self.failure("d: 010") == .value(field: "d"))
        #expect(Self.failure("d: infinite") == .value(field: "d"))
    }

    @Test(arguments: [
        ("true", true), ("True", true), ("t", true), ("1", true), ("01", true), ("0x1", true),
        ("false", false), ("False", false), ("f", false), ("0", false), ("00", false), ("0x0", false),
    ])
    func `booleans`(text: String, value: Bool) throws {
        #expect(try Self.read("flag: \(text)")["flag"] == .singular(.bool(value)))
    }

    @Test
    func `enums by name and number`() throws {
        #expect(try Self.line("kind: LIZARD") == "kind: LIZARD")
        #expect(try Self.line("kind: 2") == "kind: LIZARD")
        #expect(try Self.line("kind: HOUND") == "kind: DOG")
        #expect(try Self.line("kind: true") == "kind: true")
        #expect(try Self.line("open: -7") == "open: -7")
        #expect(Self.failure("kind: 9") == .value(field: "kind"))
        #expect(Self.failure("kind: CAT") == .value(field: "kind"))
        #expect(Self.failure("flag: TRUE") == .value(field: "flag"))
        #expect(Self.failure("flag: 2") == .range(field: "flag"))
    }

    @Test
    func `maps, oneofs and groups`() throws {
        let map =
            "map { key: \"entry1\" value: 1 }\nmap { key: \"entry2\" value: 2 }\n"
            + "map: [ { key: \"entry3\" value: 3 }, { key: \"entry4\" value: 4 } ]"
        #expect(try Self.line(map) == (1...4).map { "map { key: \"entry\($0)\" value: \($0) }" }.joined(separator: " "))
        #expect(
            try Self.line("map { key: \"a\" value: 1 } map { value: 2 key: \"a\" } map {}")
                == "map { key: \"\" value: 0 } map { key: \"a\" value: 2 }"
        )
        #expect(try Self.line("tree { key: 3 }") == "tree { key: 3 value { } }")
        #expect(Self.failure("map { key: \"a\" key: \"b\" }") == .duplicate(field: "key"))
        #expect(try Self.line("first: \"a\"") == "first: \"a\"")
        #expect(Self.failure("first: \"a\" second: \"b\"") == .oneof(name: "choice"))
        #expect(try Self.line("MyGroup { my_value: 1 }") == "MyGroup { my_value: 1 }")
        #expect(try Self.line("mygroup: { my_value: 1 }") == "MyGroup { my_value: 1 }")
    }

    @Test
    func `extension names`() throws {
        let message = try Self.read("i32: 10\n[com.example.ext]: 20\n[ com . # c\n example.message ] { i32: 1 }")
        #expect(try message.text(layout: .line) == "i32: 10 [com.example.ext]: 20 [com.example.message] { i32: 1 }")
        #expect(try Self.read(try message.text()) == message)
        #expect(Self.failure("[com.example.absent]: 1") == .field(name: "com.example.absent"))
        #expect(Self.failure("[1.a]: 1") == .syntax(expected: "a type name in brackets"))
    }

    @Test
    func `Any in its expanded form`() throws {
        let regular = #"any { type_url: "type.googleapis.com/t.Some" value: "\x0a\x05hello" }"#
        let expanded = #"any { [type.googleapis.com/t.Some] { field1: "hello" } }"#
        #expect(try Self.read(regular) == Self.read(expanded))
        #expect(try Self.line(regular) == expanded)
        #expect(try Self.read(regular).text(layout: .line) == #"any { type_url: "type.googleapis.com/t.Some" value: "\n\005hello" }"#)
        #expect(
            try Self.read(#"[example.com/a%20b/t.Some]: { field1: "x" }"#, as: "google.protobuf.Any")["type_url"]
                == .singular(.string("example.com/a%20b/t.Some"))
        )
        #expect(Self.failure(#"any { type_url: "a" [type.googleapis.com/t.Some] {} }"#) != nil)
        #expect(Self.failure(#"any { [type.googleapis.com/t.Some] {} type_url: "a" }"#) != nil)
        #expect(Self.failure("any { [type.googleapis.com/t.Absent] {} }") == .type(name: "t.Absent"))
        #expect(Self.failure("[type.googleapis.com/t.Some] {}") == .field(name: "type.googleapis.com/t.Some"))
        #expect(Self.failure("any { [type.googleapis.com/t.Need] {} }") == .required(field: "id"))
    }

    @Test
    func `Any is written expanded when the messages inside it are known at every depth`() throws {
        let expanded = "any { [type.googleapis.com/t.M] { child { } children { } tree { key: 1 value { } } } }"
        #expect(try Self.line(expanded) == expanded)
    }

    @Test
    func `one line and several lines`() throws {
        let text = "i32: 1\nchild {\n  child {\n  }\n  list: 2\n}\n"
        let message = try Self.read(text)
        #expect(try message.text() == text)
        #expect(try message.text(layout: .line) == "i32: 1 child { child { } list: 2 }")
        #expect(try Self.read(try message.text(layout: .line)) == message)
    }

    @Test
    func `the specification's file example`() throws {
        let kind = Google.ProtocolBuffers.Schema.Enum(name: "Kind", type: .closed, values: [.init("DOG", 0), .init("LIZARD", 1)])
        let schema = try Schema(messages: [
            Schema.Message(
                name: "Person",
                fields: [
                    Field("name", 1, .string),
                    Field("pet", 2, .message("Pet"), .repeated(.expanded)),
                    Field("string_value_with_escape", 3, .string),
                    Field("repeated_values", 4, .string, .repeated(.expanded)),
                ]
            ),
            Schema.Message(
                name: "Pet",
                fields: [
                    Field("kind", 1, .enum(kind)),
                    Field("name", 2, .string),
                    Field("tail_wagginess", 3, .float),
                    Field("legs", 4, .int32),
                ]
            ),
        ])
        let text = """
            # proto-file: some/proto/my_file.proto
            # proto-message: MyMessage
            # This is an example of Protobuf's text format.
            # Unlike .proto files, only shell-style line comments are supported.

            name: "John Smith"

            pet {
              kind: DOG
              name: "Fluffy"
              tail_wagginess: 0.65f
            }

            pet <
              kind: LIZARD
              name: "Lizzy"
              legs: 4
            >

            string_value_with_escape: "valid \\n escape"
            repeated_values: [ "one", "two", "three" ]
            """
        let message = try Message(text: text, as: "Person", in: schema)
        #expect(
            try message.text(layout: .line)
                == #"name: "John Smith" pet { kind: DOG name: "Fluffy" tail_wagginess: 0.65 } "#
                + #"pet { kind: LIZARD name: "Lizzy" legs: 4 } string_value_with_escape: "valid \n escape" "#
                + #"repeated_values: "one" repeated_values: "two" repeated_values: "three""#
        )
    }

    @Test
    func `the specification's first example`() throws {
        let type = Google.ProtocolBuffers.Schema.Enum(name: "Type", type: .closed, values: [.init("DATA_HALF", 1)])
        let format = Google.ProtocolBuffers.Schema.Enum(name: "Format", type: .closed, values: [.init("TENSOR_NHWC", 1)])
        let schema = try Schema(messages: [
            Schema.Message(name: "File", fields: [Field("convolution_benchmark", 1, .message("Benchmark"))]),
            Schema.Message(name: "Benchmark", fields: [Field("label", 1, .string), Field("input", 2, .message("Input"))]),
            Schema.Message(
                name: "Input",
                fields: [
                    Field("dimension", 1, .int32, .repeated(.packed)),
                    Field("data_type", 2, .enum(type)),
                    Field("format", 3, .enum(format)),
                ]
            ),
        ])
        let text = """
            convolution_benchmark {
              label: "NHWC_128x20x20x56x160"
              input {
                dimension: [128, 56, 20, 20]
                data_type: DATA_HALF
                format: TENSOR_NHWC
              }
            }
            """
        let message = try Message(text: text, as: "File", in: schema)
        #expect(try Message(text: try message.text(), as: "File", in: schema) == message)
    }

    @Test
    func `the specification's repeated, group and message examples`() throws {
        let mixed = "list: 1\nlist: 2\nlist: [3, 4, 5]\nlist: 6\nlist: [7, 8, 9]"
        #expect(try Self.read(mixed) == Self.read("list: [1, 2, 3, 4, 5, 6, 7, 8, 9]"))
        #expect(try Self.read("child: { name: \"bar\" }") == Self.read("child: < name: \"bar\" >"))
        #expect(try Self.read("child {}") == Self.read("child: {}"))
        #expect(try Self.read("children [{}, {}]") == Self.read("children: [{}, {}]"))
        #expect(Self.failure("list [1, 2, 3]") != nil)
    }

    @Test
    func `unknown fields are written by number`() throws {
        var message = try Message("t.M", in: try Self.schema())
        message.unknown = [
            .init(50, .varint(.init(UInt32(150)))),
            .init(51, .i32(1)),
            .init(52, .i64(2)),
            .init(53, .len([Byte](utf8: "\u{08}\u{01}"))),
            .init(54, .len([Byte(bitPattern: 0xFF)])),
            .init(55, .group([.init(1, .varint(.init(UInt32(3))))])),
        ]
        #expect(
            try message.text(layout: .line)
                == #"50: 150 51: 0x00000001 52: 0x0000000000000002 53 { 1: 1 } 54: "\377" 55 { 1: 3 }"#
        )
        let text = try message.text()
        #expect(Self.failure(text) == .field(name: "50"))
        #expect(try Self.read(text, unknown: .allow) == Self.read(""))
        #expect(try Self.read("1: 5 99: [ {2: 1}, <> ] 98: -inf", unknown: .allow) == Self.read("i32: 5"))
        #expect(throws: Google.ProtocolBuffers.TextFormat.Error.self) { try Self.read("absent: 1", unknown: .allow) }
    }

    @Test
    func `limits and errors with line and column`() throws {
        let limits = Google.ProtocolBuffers.Limits(depth: 2)
        #expect(try Self.read("child { child {} }", limits: limits).has("child"))
        #expect(Self.failure("child { child { child {} } }", limits: limits) == .depth(limit: 2))
        #expect(Self.failure("9 { 9 { 9 {} } }", limits: limits) == .field(name: "9"))
        #expect(throws: Google.ProtocolBuffers.TextFormat.Error.self) {
            try Self.read("9 { 9 { 9 {} } }", unknown: .allow, limits: limits)
        }
        #expect(Self.failure("i32: 1", limits: .init(size: 3)) == .size(limit: 3))
        #expect(Self.failure("", as: "t.Need") == .required(field: "id"))
        #expect(Self.failure("", as: "t.Absent") == .type(name: "t.Absent"))
        #expect(throws: Google.ProtocolBuffers.Error.depth(limit: 0)) {
            try Self.read("child {}").text(limits: .init(depth: 0))
        }
        do {
            _ = try Self.read("i32: 1\r\n  name: 2")
            Issue.record("read")
        } catch let error as Google.ProtocolBuffers.TextFormat.Error {
            #expect(error.location.description == "2:9")
        }
    }

    @Test
    func `reserved names come from descriptors`() throws {
        let schema = Google.ProtocolBuffers.Schema.descriptor
        let set = try Message(
            text: #"file { name: "r.proto" message_type { name: "R" reserved_name: ["gone"] } }"#,
            as: "google.protobuf.FileDescriptorSet",
            in: schema
        )
        #expect(try Schema(set).messages["R"]?.reservedNames == ["gone"])
    }
}
