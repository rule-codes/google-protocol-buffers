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

    static func failure(_ bytes: [Byte]) -> Google.ProtocolBuffers.TextFormat.Error? {
        #expect(throws: Google.ProtocolBuffers.TextFormat.Error.self) { try Message(text: bytes, as: "t.M", in: schema()) }
    }

    @Test
    func `text that ends too early or lacks a mark names what it lacks`() {
        #expect(Self.failure("child: 1") == .syntax(expected: "'{' or '<'"))
        #expect(Self.failure("child") == .syntax(expected: "'{' or '<'"))
        #expect(Self.failure("list: [1 2]") == .syntax(expected: "']'"))
        #expect(Self.failure("i32:") == .syntax(expected: "a number"))
        #expect(Self.failure("i32: .") == .syntax(expected: "a number"))
        #expect(Self.failure("i32: .x") == .syntax(expected: "a number"))
        #expect(Self.failure("flag:") == .syntax(expected: "a number"))
        #expect(Self.failure("i32: 0x") == .syntax(expected: "a hexadecimal digit"))
        #expect(Self.failure("i32: 0xg") == .syntax(expected: "a hexadecimal digit"))
        #expect(Self.failure("d: 1e") == .syntax(expected: "a separator after the number"))
        #expect(Self.failure("d: 1e+") == .syntax(expected: "a separator after the number"))
        #expect(Self.failure("d: 1ex") == .syntax(expected: "a separator after the number"))
        #expect(Self.failure("name: \"\\") == .escape)
        #expect(Self.failure("name: 1") == .syntax(expected: "a string"))
        #expect(Self.failure("child { 'a' }") == .syntax(expected: "an identifier"))
        #expect(Self.failure("1.5: 2") == .syntax(expected: "a decimal field number"))
        #expect(Self.failure("child {} 07: 2") == .syntax(expected: "a decimal field number"))
        #expect(Self.failure("old 1") == .syntax(expected: "':'"))
        #expect(Self.failure("old [1]") == .syntax(expected: "':'"))
    }

    @Test
    func `a name in brackets is a type name, with its host in front for an Any`() {
        #expect(Self.failure("[a%2]: 1") == .syntax(expected: "two hexadecimal digits after '%'"))
        #expect(Self.failure("[a%g0/t.Some]: 1") == .syntax(expected: "two hexadecimal digits after '%'"))
        #expect(Self.failure("[a%0g/t.Some]: 1") == .syntax(expected: "two hexadecimal digits after '%'"))
        #expect(Self.failure("[a{]: 1") == .syntax(expected: "']'"))
        #expect(Self.failure("[a") == .syntax(expected: "']'"))
        #expect(Self.failure("[a.b2_c]: 1") == .field(name: "a.b2_c"))
        #expect(Self.failure("[a..b]: 1") == .syntax(expected: "a type name in brackets"))
        #expect(Self.failure("[a-b]: 1") == .syntax(expected: "a type name in brackets"))
        #expect(Self.failure("[/t.Some]: 1") == .syntax(expected: "a type name in brackets"))
    }

    @Test
    func `a map entry has a key and a value and nothing else`() throws {
        #expect(Self.failure("map { key \"a\" }") == .syntax(expected: "':'"))
        #expect(Self.failure("map { value 1 }") == .syntax(expected: "':'"))
        #expect(Self.failure("map { other: 1 }") == .field(name: "other"))
        #expect(Self.failure("map { value: 1 value: 2 }") == .duplicate(field: "value"))
        #expect(try Self.line("tree { key: 1 value { i32: 2 } } tree { value { i32: 3 } }") == "tree { key: 0 value { i32: 3 } } tree { key: 1 value { i32: 2 } }")
    }

    @Test
    func `an error stands at the byte that is wrong`() {
        let bad = Self.failure([Byte](utf8: "name: \"é\n") + [Byte(bitPattern: 0xFF)])
        #expect(bad?.reason == .utf8)
        #expect(bad?.location.description == "2:1")
        let nul = Self.failure([Byte](utf8: "# a\n# \u{0}"))
        #expect(nul?.location.description == "2:3")
        let escape = Self.failure([Byte](utf8: "name: \"ab\\q\""))
        #expect(escape?.reason == .escape)
        #expect(escape?.location.description == "1:10")
    }

    @Test
    func `a whole number ends exactly at the range of its kind`() throws {
        #expect(try Self.line("i32: 2147483647") == "i32: 2147483647")
        #expect(try Self.line("i32: -2147483648") == "i32: -2147483648")
        #expect(Self.failure("i32: 2147483648") == .range(field: "i32"))
        #expect(Self.failure("i32: -2147483649") == .range(field: "i32"))
        #expect(try Self.line("i64: 9223372036854775807") == "i64: 9223372036854775807")
        #expect(try Self.line("i64: -9223372036854775808") == "i64: -9223372036854775808")
        #expect(Self.failure("i64: 9223372036854775808") == .range(field: "i64"))
        #expect(Self.failure("i64: -9223372036854775809") == .range(field: "i64"))
        #expect(Self.failure("i64: -18446744073709551615") == .range(field: "i64"))
        #expect(try Self.line("u32: 4294967295 u64: 18446744073709551615") == "u32: 4294967295 u64: 18446744073709551615")
        #expect(Self.failure("u32: 4294967296") == .range(field: "u32"))
    }

    @Test
    func `text is written with the escapes it needs`() throws {
        var message = try Message("t.M", in: Self.schema())
        try message.set(.bool(true), at: "flag")
        try message.set(.string("\t\n\r\"\\\u{1}\u{7F} ~é"), at: "name")
        try message.set(.bytes([Byte](utf8: "\t\n\r\"\\é")), at: "data")
        #expect(
            try message.text(layout: .line)
                == #"flag: true name: "\t\n\r\"\\\001\177 ~é" data: "\t\n\r\"\\\303\251""#
        )
    }

    @Test
    func `a group is written by its type's name only where its field is named for it`() throws {
        let schema = try Schema(messages: [
            Schema.Message(name: "Item", fields: [Field("item", 1, .message("Item", .delimited)), Field("other", 2, .message("Item", .delimited))])
        ])
        let message = try Message(text: "Item { } other { item { } }", as: "Item", in: schema)
        #expect(try message.text(layout: .line) == "Item { } other { Item { } }")
        #expect(throws: Google.ProtocolBuffers.TextFormat.Error.self) { try Message(text: "ITEM { }", as: "Item", in: schema) }
    }

    @Test
    func `an Any stays as it is where it cannot be expanded in full`() throws {
        func any(_ name: String, _ hex: String) throws -> String {
            var message = try Message("google.protobuf.Any", in: Self.schema())
            try message.set(.string(name), at: "type_url")
            try message.set(.bytes(Fixture.bytes(hex)), at: "value")
            return try message.text(in: Self.schema(), layout: .line)
        }
        #expect(try any("a/t.Some", "0a0178") == #"[a/t.Some] { field1: "x" }"#)
        #expect(try any("a", "") == #"type_url: "a""#)
        #expect(try any("/t.Some", "") == #"type_url: "/t.Some""#)
        #expect(try any("a b/t.Some", "") == #"type_url: "a b/t.Some""#)
        #expect(try any("a/t..Some", "") == #"type_url: "a/t..Some""#)
        #expect(try any("a/t.Absent", "") == #"type_url: "a/t.Absent""#)
        #expect(try any("a/t.Some", "0a") == #"type_url: "a/t.Some" value: "\n""#)
        #expect(try any("a/t.Some", "1001") == #"type_url: "a/t.Some" value: "\020\001""#)
        #expect(try any("a/t.M", "5a029a0601") == #"type_url: "a/t.M" value: "Z\002\232\006\001""#)
        #expect(try any("a/t.M", "62010172050a01611001") == #"[a/t.M] { list: 1 map { key: "a" value: 1 } }"#)
        #expect(try any("a/t.M", "6a03980601") == #"type_url: "a/t.M" value: "j\003\230\006\001""#)
        #expect(try any("a/t.M", "a2010508001201ff") == #"type_url: "a/t.M" value: "\242\001\005\010\000\022\001\377""#)
        #expect(try any("a/t.M", "a201070800120398 0601") == #"type_url: "a/t.M" value: "\242\001\007\010\000\022\003\230\006\001""#)
        let known = try Self.read("any { [a/t.Some] { } }")
        guard case .singular(.message(var held)) = known["any"] else {
            Issue.record("no any")
            return
        }
        held.unknown = [.init(9, .i32(1))]
        #expect(try held.text(in: Self.schema(), layout: .line) == #"type_url: "a/t.Some" 9: 0x00000001"#)
    }

    @Test
    func `an expanded Any is refused where its bytes are too many or the type has no place for them`() throws {
        let numbers = Schema.Message(name: "N", fields: [Field("d", 1, .double, .repeated(.packed))])
        let schema = try Schema(messages: [numbers, Google.ProtocolBuffers.`Any`.type])
        let text = "[a/N] { d: [1, 2, 3, 4, 5, 6, 7, 8] }"
        let name = "google.protobuf.Any"
        #expect(try Message(text: text, as: name, in: schema)["value"] != nil)
        #expect(#expect(throws: Google.ProtocolBuffers.TextFormat.Error.self) { try Message(text: text, as: name, in: schema, limits: .init(size: 50)) }?.reason == .size(limit: 50))
        let bare = try Schema(messages: [numbers, Schema.Message(name: name, fields: [])])
        #expect(#expect(throws: Google.ProtocolBuffers.TextFormat.Error.self) { try Message(text: "[a/N] { }", as: name, in: bare) }?.reason == .value(field: "1"))
    }

    @Test
    func `unknown bytes are written as fields only where they are fields within the limit`() throws {
        var message = try Message("t.M", in: Self.schema())
        message.unknown = [.init(50, .len([])), .init(51, .len(Fixture.bytes("0a020801")))]
        #expect(try message.text(layout: .line) == #"50: "" 51 { 1 { 1: 1 } }"#)
        #expect(try message.text(layout: .line, limits: .init(depth: 1)) == #"50: "" 51 { 1: "\010\001" }"#)
        #expect(try message.text(layout: .line, limits: .init(depth: 0)) == #"50: "" 51: "\n\002\010\001""#)
    }

    @Test
    func `the depth of text is counted from the outside in`() throws {
        let limits = Google.ProtocolBuffers.Limits(depth: 1)
        #expect(try Self.read("children {} child {}", limits: limits).has("children"))
        let siblings = try Self.read("children {} children {}", limits: limits)
        #expect(try siblings.text(limits: limits) == "children {\n}\nchildren {\n}\n")
        #expect(throws: Google.ProtocolBuffers.Error.depth(limit: 1)) { try Self.read("child { child {} }").text(limits: limits) }
    }

    @Test
    func `separators and spaces stand where the format has them`() throws {
        #expect(try Self.line("map { key: \"a\", value: 1; } map { key: \"b\"; value: 2, }") == "map { key: \"a\" value: 1 } map { key: \"b\" value: 2 }")
        #expect(try Self.line("old { x: 1; y: 2, z: 3 } i32: 1") == "i32: 1")
        #expect(try Self.line("old: - inf old: - 1 old:\n'a' 'b' old: x i32: 1") == "i32: 1")
        #expect(try Self.line("d: - inf") == "d: -inf")
        #expect(try Self.line("old: 0777 i64: 0777") == "i64: 511")
        #expect(Self.failure("i32: 1e3") == .value(field: "i32"))
        let schema = try Schema(messages: [Schema.Message(name: "M", fields: [Field("m", 1, .bool, .map(key: .bool))])])
        #expect(try Message(text: "m { key: true value: \n true }", as: "M", in: schema).text(layout: .line) == "m { key: true value: true }")
    }

    @Test
    func `an error of a field stands at its name, past the space before it`() {
        #expect(Self.failure([Byte](utf8: "i32: 1\n  absent: 2"))?.location.description == "2:3")
        #expect(Self.failure([Byte](utf8: "i32: 1\n  i32: 2"))?.location.description == "2:3")
    }

    @Test
    func `text as long as the limit is read`() throws {
        #expect(try Self.read("i32: 1", limits: .init(size: 6)).has("i32"))
        #expect(Self.failure("i32: 1", limits: .init(size: 5)) == .size(limit: 5))
    }
}
