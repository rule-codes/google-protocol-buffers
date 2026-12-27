import Google_Protocol_Buffers_JSON
import Testing

@Suite
struct `Google.ProtocolBuffers.JSON Tests` {}

extension `Google.ProtocolBuffers.JSON Tests` {
    @Test
    func `32-bit integers are numbers, and are read from numbers, text and exponents`() throws {
        let canonical = #"{"int32":-10,"fixed32":1,"uint32":4294967295,"sint32":0,"sfixed32":2147483647}"#
        #expect(try Fixture.again(canonical, "t.Scalars") == canonical)
        let other = #"{"int32":"-10","fixed32":1.0,"uint32":"4.294967295e9","sint32":0e5,"sfixed32":"2147483647"}"#
        #expect(try Fixture.again(other, "t.Scalars") == canonical)
        #expect(try Fixture.again(#"{"int32":1e2}"#, "t.Scalars") == #"{"int32":100}"#)
        #expect(try Fixture.again(#"{"int32":"1E+2"}"#, "t.Scalars") == #"{"int32":100}"#)
    }

    @Test
    func `64-bit integers are text, exact up to the ends of their ranges`() throws {
        let canonical = #"{"int64":"-9223372036854775808","fixed64":"9223372036854775808","uint64":"18446744073709551615","sint64":"9223372036854775807","sfixed64":"-10"}"#
        #expect(try Fixture.again(canonical, "t.Scalars") == canonical)
        let bare = #"{"int64":-9223372036854775808,"fixed64":9223372036854775808,"uint64":18446744073709551615,"sint64":9223372036854775807,"sfixed64":-1e1}"#
        #expect(try Fixture.again(bare, "t.Scalars") == canonical)
    }

    @Test(arguments: [
        #"{"int32":2147483648}"#, #"{"int32":-2147483649}"#, #"{"uint32":-1}"#, #"{"uint64":18446744073709551616}"#,
        #"{"int64":"9223372036854775808"}"#, #"{"int32":1e100}"#, #"{"int32":"1e99999999999"}"#,
    ])
    func `an integer outside its range is refused`(json: String) {
        #expect(Fixture.reason(json, "t.Scalars") == .range)
    }

    @Test(arguments: [#"{"int32":1.5}"#, #"{"int32":""}"#, #"{"int32":" 1"}"#, #"{"int32":"+1"}"#, #"{"int64":"01"}"#, #"{"double_value":""}"#])
    func `a fraction and text that is no number are refused`(json: String) {
        #expect(Fixture.reason(json, "t.Scalars") == .number)
    }

    @Test
    func `floating point numbers, NaN and the infinities`() throws {
        let canonical = #"{"floatValue":1.1,"doubleValue":-10}"#
        #expect(try Fixture.again(canonical, "t.Scalars") == canonical)
        #expect(try Fixture.again(#"{"floatValue":"1.1","doubleValue":"-1e1"}"#, "t.Scalars") == canonical)
        for text in ["NaN", "Infinity", "-Infinity"] {
            let json = #"{"floatValue":"\#(text)","doubleValue":"\#(text)"}"#
            #expect(try Fixture.again(json, "t.Scalars") == json)
        }
        #expect(try Fixture.again(#"{"doubleValue":-0.0}"#, "t.Scalars") == #"{"doubleValue":-0.0}"#)
        #expect(Fixture.reason(#"{"floatValue":3.502823e38}"#, "t.Scalars") == .range)
        #expect(Fixture.reason(#"{"doubleValue":"1e400"}"#, "t.Scalars") == .range)
    }

    @Test
    func `bool, string and bytes`() throws {
        let canonical = #"{"boolValue":true,"stringValue":"Hello World!","bytesValue":"YWJjMTIzIT8kKiYoKSctPUB+"}"#
        #expect(try Fixture.again(canonical, "t.Scalars") == canonical)
        #expect(Fixture.reason(#"{"boolValue":"true"}"#, "t.Scalars") == .expected(.bool))
        #expect(Fixture.reason(#"{"stringValue":1}"#, "t.Scalars") == .expected(.string))
    }

    @Test(arguments: ["+/8=", "+/8", "-_8=", "-_8"])
    func `bytes are read from both alphabets, with and without padding`(text: String) throws {
        #expect(try Fixture.again(#"{"bytesValue":"\#(text)"}"#, "t.Scalars") == #"{"bytesValue":"+/8="}"#)
    }

    @Test
    func `text that is no base64 is refused`() {
        #expect(Fixture.reason(#"{"bytesValue":"!!"}"#, "t.Scalars") == .format)
    }

    @Test
    func `field names are read in both forms and written in either`() throws {
        #expect(try Fixture.again(#"{"fooBar":1,"g":null,"@other":2}"#) == #"{"fooBar":1,"@other":2}"#)
        #expect(try Fixture.again(#"{"foo_bar":1,"renamed":2}"#) == #"{"fooBar":1,"@other":2}"#)
        let declared = Fixture.Options(printsDeclaredNames: true)
        #expect(try Fixture.write(Fixture.read(#"{"fooBar":1,"@other":2}"#), declared) == #"{"foo_bar":1,"renamed":2}"#)
    }

    @Test
    func `json_name is read from a descriptor`() throws {
        let descriptor: [Byte] = [
            0x0a, 0x1b, 0x22, 0x19, 0x0a, 0x01, 0x4d, 0x12, 0x14, 0x0a, 0x03, 0x61, 0x5f, 0x62, 0x18, 0x01, 0x20,
            0x01, 0x28, 0x05, 0x52, 0x07, 0x72, 0x65, 0x6e, 0x61, 0x6d, 0x65, 0x64,
        ].map { Byte(bitPattern: $0) }
        let schema = try Fixture.Schema(decoding: descriptor)
        #expect(schema.messages["M"]?.field("a_b")?.jsonName == "renamed")
    }

    @Test
    func `extensions are members named in brackets`() throws {
        let json = #"{"[t.extra]":5}"#
        #expect(try Fixture.again(json) == json)
    }

    @Test
    func `enums are names, and numbers when unknown`() throws {
        #expect(try Fixture.again(#"{"color":"FOO_BAR","colors":[1,"UNKNOWN",7]}"#) == #"{"color":"FOO_BAR","colors":["FOO_BAR","UNKNOWN",7]}"#)
        #expect(try Fixture.write(Fixture.read(#"{"color":"FOO_BAR"}"#), Fixture.Options(printsEnumNumbers: true)) == #"{"color":1}"#)
        #expect(Fixture.reason(#"{"color":"NOPE"}"#) == .name("NOPE"))
        #expect(Fixture.reason(#"{"closed":7}"#) == .range)
    }

    @Test
    func `an aliased number is read from every name and written as the first`() throws {
        #expect(try Fixture.again(#"{"color":"NEW_NAME"}"#) == #"{"color":"OLD_NAME"}"#)
        #expect(try Fixture.again(#"{"color":"OLD_NAME"}"#) == #"{"color":"OLD_NAME"}"#)
    }

    @Test
    func `maps, repeated fields and messages`() throws {
        let json = #"{"counts":{"a":1,"b":2},"byId":{"-1":{"x":1},"10":{"y":"z"}},"flags":{"false":"n","true":"y"},"numbers":[1,2],"child":{},"children":[{"x":1},{}]}"#
        #expect(try Fixture.again(json) == json)
        #expect(Fixture.reason(#"{"flags":{"yes":"y"}}"#) == .format)
        #expect(Fixture.reason(#"{"numbers":1}"#) == .expected(.array))
        #expect(Fixture.reason(#"{"counts":[]}"#) == .expected(.object))
    }

    @Test
    func `of a oneof and of a repeated key the last wins`() throws {
        #expect(try Fixture.again(#"{"text":"a","number":1}"#) == #"{"number":1}"#)
        #expect(try Fixture.again(#"{"number":1,"text":"a"}"#) == #"{"text":"a"}"#)
        #expect(try Fixture.again(#"{"number":1,"text":null}"#) == #"{"number":1}"#)
        #expect(try Fixture.again(#"{"fooBar":1,"foo_bar":2}"#) == #"{"fooBar":2}"#)
        #expect(try Fixture.again(#"{"fooBar":1,"fooBar":null}"#) == "{}")
    }

    @Test
    func `null leaves a field unset and is refused inside a list or a map`() throws {
        #expect(try Fixture.again(#"{"fooBar":null,"numbers":null,"counts":null,"child":null,"wrapped":null,"when":null}"#) == "{}")
        #expect(Fixture.reason(#"{"numbers":[null]}"#) == .null)
        #expect(Fixture.reason(#"{"counts":{"a":null}}"#) == .null)
        #expect(Fixture.reason(#"{"children":[null]}"#) == .null)
        #expect(Fixture.reason(#"{"other":null}"#) == .field(name: "other"))
    }

    @Test
    func `NullValue is a value that null sets`() throws {
        let message = try Fixture.read(#"{"nothing":null}"#)
        #expect(message.has("nothing"))
        #expect(try Fixture.write(message) == #"{"nothing":null}"#)
    }

    @Test
    func `Timestamp is RFC 3339 text in Z, with 0, 3, 6 or 9 digits`() throws {
        for text in ["1972-01-01T10:00:20.021Z", "1972-01-01T10:00:20Z", "1972-01-01T10:00:20.000100Z", "9999-12-31T23:59:59.999999999Z", "0001-01-01T00:00:00Z", "1969-12-31T23:59:59.500Z"] {
            #expect(try Fixture.again(#"{"when":"\#(text)"}"#) == #"{"when":"\#(text)"}"#)
        }
        #expect(try Fixture.again(#"{"when":"1972-01-01T11:30:20.5+01:30"}"#) == #"{"when":"1972-01-01T10:00:20.500Z"}"#)
    }

    @Test(arguments: [
        "1972-01-01t10:00:20Z", "1972-01-01T10:00:20z", "1972-01-01T10:00:20", "1972-01-01 10:00:20Z", "1972-01-01T10:00:60Z",
        "1972-01-01T10:00:20.0000000001Z", "0000-01-01T00:00:00Z", "10000-01-01T00:00:00Z", "9999-12-31T23:59:59-01:00",
    ])
    func `a Timestamp that is not the strict form is refused`(text: String) {
        #expect(Fixture.reason(#"{"when":"\#(text)"}"#) == .format)
    }

    @Test
    func `Duration is seconds with up to nine digits and s`() throws {
        for text in ["1s", "0s", "1.000340012s", "1.500s", "-0.500s", "-3.000001s", "315576000000s"] {
            #expect(try Fixture.again(#"{"elapsed":"\#(text)"}"#) == #"{"elapsed":"\#(text)"}"#)
        }
        #expect(try Fixture.again(#"{"elapsed":"1.5s"}"#) == #"{"elapsed":"1.500s"}"#)
        for text in ["1", "s", ".5s", "1.s", "+1s", "1e3s", "1.0000000001s", "315576000001s", "PT1S"] {
            #expect(Fixture.reason(#"{"elapsed":"\#(text)"}"#) == .format, "\(text)")
        }
    }

    @Test
    func `FieldMask is one text of camel case paths`() throws {
        let message = try Fixture.read(#"{"mask":"f.fooBar,h"}"#)
        #expect(try Fixture.write(message) == #"{"mask":"f.fooBar,h"}"#)
        let mask = try #require(message["mask"].flatMap { if case .singular(let value) = $0 { value.message } else { nil } })
        #expect(try Google.ProtocolBuffers.FieldMask(mask).paths == ["f.foo_bar", "h"])
        #expect(try Fixture.again(#"{"mask":""}"#) == #"{"mask":""}"#)
        #expect(Fixture.reason(#"{"mask":"foo_bar"}"#) == .format)
    }

    @Test(arguments: ["x_0", "fooBar", "foo__bar", "trailing_"])
    func `a path that camel case would not give back is not written`(path: String) throws {
        var message = try Fixture.read("{}")
        try message.set(.message(Google.ProtocolBuffers.FieldMask([path]).message), at: "mask")
        #expect(throws: Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: [.field("mask")])) {
            try message.json(in: Fixture.schema())
        }
    }

    @Test
    func `Struct, Value and ListValue are any JSON`() throws {
        let json = #"{"object":{"a":null,"b":[1,2.5,"c",true,{"d":{}}]},"anything":{"e":[]},"list":[null,"x",[]]}"#
        #expect(try Fixture.again(json) == json)
        for value in ["null", "1", "\"s\"", "false", "[]", "{}"] {
            #expect(try Fixture.again(#"{"anything":\#(value)}"#) == #"{"anything":\#(value)}"#)
            #expect(try Fixture.again(value, "google.protobuf.Value") == value)
        }
    }

    @Test
    func `a number of a Value that is not finite is not written`() throws {
        let message = try Fixture.Message("google.protobuf.Value", in: Fixture.schema())
        var infinite = message
        try infinite.set(.double(.infinity), at: "number_value")
        #expect(throws: Google.ProtocolBuffers.JSON.Error(.unrepresentable)) { try infinite.json(in: Fixture.schema()) }
        #expect(throws: Google.ProtocolBuffers.JSON.Error(.unrepresentable)) { try message.json(in: Fixture.schema()) }
    }

    @Test
    func `wrappers are what they wrap`() throws {
        #expect(try Fixture.again(#"{"wrapped":2}"#) == #"{"wrapped":"2"}"#)
        #expect(try Fixture.again(#"{"wrapped":"0"}"#) == #"{"wrapped":"0"}"#)
        for (name, json) in [
            ("DoubleValue", "1.5"), ("FloatValue", "\"NaN\""), ("Int64Value", "\"2\""), ("UInt64Value", "\"18446744073709551615\""),
            ("Int32Value", "0"), ("UInt32Value", "2"), ("BoolValue", "true"), ("StringValue", "\"foo\""), ("BytesValue", "\"YWI=\""),
        ] {
            #expect(try Fixture.again(json, "google.protobuf.\(name)") == json)
        }
    }

    @Test
    func `Empty is an empty object and nothing special`() throws {
        #expect(try Fixture.again(#"{"empty":{}}"#) == #"{"empty":{}}"#)
        let packed = #"{"payload":{"@type":"type.googleapis.com/google.protobuf.Empty"}}"#
        #expect(try Fixture.again(packed) == packed)
        #expect(Fixture.reason(#"{"empty":{"value":{}}}"#) == .field(name: "value"))
    }

    @Test
    func `Any holds a message with its type beside its fields`() throws {
        let json = #"{"payload":{"@type":"type.googleapis.com/t.Child","x":1,"y":"hello world"}}"#
        #expect(try Fixture.again(json) == json)
        let late = #"{"payload":{"x":1,"y":"hello world","@type":"type.googleapis.com/t.Child"}}"#
        #expect(try Fixture.again(late) == json)
        #expect(try Fixture.again(#"{"payload":{}}"#) == #"{"payload":{}}"#)
    }

    @Test
    func `Any holds a well-known type under value`() throws {
        for (name, value) in [
            ("Duration", "\"3.100s\""), ("Timestamp", "\"1970-01-01T00:00:00Z\""), ("Struct", "{\"a\":1}"), ("Value", "null"),
            ("ListValue", "[1]"), ("FieldMask", "\"a.bC\""), ("Int32Value", "5"),
            ("Any", "{\"@type\":\"type.googleapis.com/t.Child\",\"x\":1}"),
        ] {
            let json = #"{"payload":{"@type":"type.googleapis.com/google.protobuf.\#(name)","value":\#(value)}}"#
            #expect(try Fixture.again(json) == json)
        }
    }

    @Test
    func `an Any without its type, of an unknown type or with more members is refused`() {
        #expect(Fixture.reason(#"{"payload":{"x":1}}"#) == .required(field: "@type"))
        #expect(Fixture.reason(#"{"payload":{"@type":"type.googleapis.com/t.None"}}"#) == .type(name: "t.None"))
        #expect(Fixture.reason(#"{"payload":{"@type":"t.Child"}}"#) == .type(name: "t.Child"))
        #expect(Fixture.reason(#"{"payload":{"@type":"a/google.protobuf.Duration"}}"#) == .required(field: "value"))
        #expect(Fixture.reason(#"{"payload":{"@type":"a/google.protobuf.Duration","value":"1s","x":1}}"#) == .field(name: "x"))
    }

    @Test
    func `fields that hold their default are left out or written`() throws {
        let message = try Fixture.read(#"{"implicit":0,"numbers":[],"counts":{},"fooBar":0}"#)
        #expect(try Fixture.write(message) == #"{"fooBar":0}"#)
        #expect(
            try Fixture.write(message, Fixture.Options(printsDefaults: true))
                == #"{"fooBar":0,"colors":[],"counts":{},"byId":{},"flags":{},"numbers":[],"children":[],"implicit":0}"#
        )
    }

    @Test
    func `unknown members are refused, or skipped when the caller says`() throws {
        let json = #"{"nope":{"deep":[1]},"color":"NOPE","colors":["NOPE","FOO_BAR"],"closed":7,"child":{"z":1},"fooBar":1}"#
        #expect(Fixture.reason(json) == .field(name: "nope"))
        let skip = Fixture.Options(unknown: .skip)
        #expect(try Fixture.again(json, "t.Shapes", skip) == #"{"fooBar":1,"colors":["FOO_BAR"],"child":{}}"#)
    }

    @Test
    func `an error names the path of its field`() {
        #expect(throws: Google.ProtocolBuffers.JSON.Error(.expected(.number), at: [.field("children"), .index(1), .field("x")])) {
            try Fixture.read(#"{"children":[{},{"x":true}]}"#)
        }
        #expect(throws: Google.ProtocolBuffers.JSON.Error(.number, at: [.field("byId"), .key("3"), .field("x")])) {
            try Fixture.read(#"{"byId":{"3":{"x":"a"}}}"#)
        }
    }

    @Test
    func `syntax, required fields and limits are typed errors`() throws {
        guard case .syntax = Fixture.reason("{") else {
            Issue.record("no syntax error")
            return
        }
        #expect(Fixture.reason("[]") == .expected(.object))
        #expect(Fixture.reason("{}", "t.Required") == .required(field: "id"))
        #expect(Fixture.reason("{}", "t.None") == .type(name: "t.None"))
        let shallow = Fixture.Options(limits: Google.ProtocolBuffers.Limits(depth: 2))
        #expect(throws: Google.ProtocolBuffers.JSON.Error.self) {
            try Fixture.read(#"{"anything":[[[[1]]]]}"#, "t.Shapes", shallow)
        }
        let small = Fixture.Options(limits: Google.ProtocolBuffers.Limits(size: 1))
        #expect(throws: Google.ProtocolBuffers.JSON.Error(.size(limit: 1))) { try Fixture.read("{}", "t.Shapes", small) }
    }

    @Test
    func `JSON and the wire format give the same message`() throws {
        let message = try Fixture.read(#"{"fooBar":3,"byId":{"1":{"x":2}},"object":{"a":[1]},"when":"2000-01-01T00:00:00Z","wrapped":"4"}"#)
        let schema = try Fixture.schema()
        #expect(try Fixture.Message(decoding: message.bytes(), as: "t.Shapes", in: schema) == message)
    }

    static func refusal(_ message: Fixture.Message, _ schema: Fixture.Schema? = nil, _ options: Fixture.Options = .init()) -> Google.ProtocolBuffers.JSON.Error? {
        #expect(throws: Google.ProtocolBuffers.JSON.Error.self) { try message.jsonBytes(in: schema ?? Fixture.schema(), options: options) }
    }

    @Test(arguments: ["1.", "1.e1", "1e", "1e+", "01", "-", "", ".5", "+1", "1x", "0x1", " 1"])
    func `text that is no JSON number is no number`(text: String) {
        #expect(Fixture.reason(#"{"int32":"\#(text)"}"#, "t.Scalars") == .number)
        #expect(Fixture.reason(#"{"doubleValue":"\#(text)"}"#, "t.Scalars") == .number)
    }

    @Test
    func `a whole number may be written with a fraction of zeros or an exponent`() throws {
        for (text, value) in [
            ("1.0", 1), ("1.5e1", 15), ("150e-1", 15), ("0e9999999", 0), ("-0", 0), ("0.00", 0), ("1000e-3", 1), ("-2.50E+1", -25), ("1e9", 1_000_000_000), ("0.0000000001e10", 1),
        ] {
            #expect(try Fixture.again(#"{"int32":"\#(text)"}"#, "t.Scalars") == #"{"int32":\#(value)}"#, "\(text)")
        }
        #expect(try Fixture.again(#"{"uint64":"1e19"}"#, "t.Scalars") == #"{"uint64":"10000000000000000000"}"#)
        #expect(try Fixture.again(#"{"uint64":"0.00001e20"}"#, "t.Scalars") == #"{"uint64":"1000000000000000"}"#)
        for text in ["1.5", "15e-2", "1e-1000000"] {
            #expect(Fixture.reason(#"{"int32":"\#(text)"}"#, "t.Scalars") == .number, "\(text)")
        }
        for text in ["1e20", "1e21", "1e1000000", "1e1000001", "1e-1000001", "1e99999999999999999999", "18446744073709551616", "99999999999999999999"] {
            #expect(Fixture.reason(#"{"uint64":"\#(text)"}"#, "t.Scalars") == .range, "\(text)")
        }
    }

    @Test
    func `a number too large for its kind is out of range`() throws {
        #expect(Fixture.reason(#"{"doubleValue":"1e999"}"#, "t.Scalars") == .range)
        #expect(Fixture.reason(#"{"floatValue":1e39}"#, "t.Scalars") == .range)
        let infinite = IETF.RFC.`8259`.Number(unchecked: .float(.infinity), original: IETF.RFC.`8259`.Number(1).original)
        #expect(throws: Google.ProtocolBuffers.JSON.Error(.range)) {
            try Fixture.Message(json: .number(infinite), as: "google.protobuf.Value", in: Fixture.schema())
        }
    }

    @Test
    func `a map is read and written with every kind of key`() throws {
        let kinds: [(Fixture.Field.Kind, String, String)] = [
            (.int32, "-2147483648", "2147483648"), (.int64, "-9223372036854775808", "9223372036854775808"),
            (.uint32, "4294967295", "4294967296"), (.uint64, "18446744073709551615", "18446744073709551616"),
        ]
        for (kind, key, beyond) in kinds {
            let schema = try Fixture.Schema(messages: [.init(name: "M", fields: [.init("m", 1, .bool, .map(key: kind))])])
            func read(_ key: String) throws -> Fixture.Message {
                try Fixture.Message(decodingJSON: #"{"m":{"\#(key)":true}}"#.utf8.map { Byte(bitPattern: $0) }, as: "M", in: schema)
            }
            #expect(try String(decoding: read(key).jsonBytes(in: schema).map(\.bitPattern), as: UTF8.self) == #"{"m":{"\#(key)":true}}"#)
            #expect(throws: Google.ProtocolBuffers.JSON.Error(.range, at: [.field("m"), .key(beyond)])) { try read(beyond) }
        }
    }

    @Test
    func `an enum is a name or a number`() {
        #expect(Fixture.reason(#"{"color":true}"#) == .expected(.string))
        #expect(Fixture.reason(#"{"colors":[null]}"#) == .null)
        #expect(Fixture.reason(#"{"color":1.5}"#) == .number)
    }

    @Test
    func `an Any that cannot be packed or unpacked says why`() throws {
        #expect(Fixture.reason(#"{"payload":{"@type":"a/t.Required"}}"#) == .wire(.required(field: "id")))
        func any(_ url: String, _ bytes: [Byte]) throws -> Fixture.Message {
            var message = try Fixture.Message("google.protobuf.Any", in: Fixture.schema())
            try message.set(.string(url), at: "type_url")
            try message.set(.bytes(bytes), at: "value")
            return message
        }
        #expect(try Self.refusal(any("t.Child", [])) == .init(.type(name: "t.Child")))
        #expect(try Self.refusal(any("a/t.None", [])) == .init(.type(name: "t.None")))
        #expect(try Self.refusal(any("", [Byte(bitPattern: 8)])) == .init(.type(name: "")))
        #expect(try Self.refusal(any("a/t.Child", [Byte(bitPattern: 8)])) == .init(.wire(.truncated(offset: 1))))
    }

    @Test
    func `an Any of a well-known type needs no such type in the schema`() throws {
        let schema = try Fixture.Schema(messages: [Google.ProtocolBuffers.`Any`.type])
        let json = #"{"@type":"a/google.protobuf.Duration","value":"1s"}"#
        let message = try Fixture.Message(decodingJSON: json.utf8.map { Byte(bitPattern: $0) }, as: "google.protobuf.Any", in: schema)
        #expect(try String(decoding: message.jsonBytes(in: schema).map(\.bitPattern), as: UTF8.self) == json)
    }

    @Test
    func `a well-known message outside what its document allows is not written`() throws {
        func message(_ name: String, _ value: Google.ProtocolBuffers.Message.Value, at number: Google.ProtocolBuffers.FieldNumber) throws -> Fixture.Message {
            var message = try Fixture.Message("google.protobuf.\(name)", in: Fixture.schema())
            try message.set(value, at: number)
            return message
        }
        #expect(try Self.refusal(message("Timestamp", .int64(253_402_300_800), at: 1)) == .init(.unrepresentable))
        #expect(try Self.refusal(message("Timestamp", .int32(-1), at: 2)) == .init(.unrepresentable))
        #expect(try Self.refusal(message("Duration", .int64(315_576_000_001), at: 1)) == .init(.unrepresentable))
        let nanoseconds = try message("Duration", .int32(-5), at: 2)
        #expect(try Fixture.write(nanoseconds) == "\"-0.000000005s\"")
    }

    @Test
    func `a schema whose well-known type lacks its fields gives an error`() throws {
        for (name, json) in [("Timestamp", "\"1970-01-01T00:00:01Z\""), ("BoolValue", "true"), ("Value", "1"), ("Any", #"{"@type":"a/google.protobuf.Any","value":{}}"#)] {
            let full = "google.protobuf.\(name)"
            let schema = try Fixture.Schema(messages: [.init(name: full, fields: [])])
            #expect(throws: Google.ProtocolBuffers.JSON.Error(.type(name: full))) {
                try Fixture.Message(decodingJSON: json.utf8.map { Byte(bitPattern: $0) }, as: full, in: schema)
            }
        }
        for name in ["google.protobuf.BoolValue", "google.protobuf.Value"] {
            let schema = try Fixture.Schema(messages: [.init(name: name, fields: [])])
            #expect(try Self.refusal(Fixture.Message(name, in: schema), schema) == .init(.unrepresentable))
        }
    }

    @Test
    func `required fields, depth and size are checked before anything is written`() throws {
        #expect(try Self.refusal(Fixture.Message("t.Required", in: Fixture.schema())) == .init(.required(field: "id")))
        let child = try Fixture.read(#"{"child":{}}"#)
        #expect(Self.refusal(child, nil, .init(limits: .init(depth: 0))) == .init(.depth(limit: 0), at: [.field("child")]))
        #expect(try Fixture.write(child, .init(limits: .init(depth: 1))) == #"{"child":{}}"#)
        #expect(Self.refusal(child, nil, .init(limits: .init(size: 11))) == .init(.size(limit: 11)))
        #expect(try Fixture.write(child, .init(limits: .init(size: 12))) == #"{"child":{}}"#)
        #expect(try Fixture.read(#"{"child":{}}"#, "t.Shapes", .init(limits: .init(depth: 1, size: 12))) == child)
        #expect(throws: Google.ProtocolBuffers.JSON.Error(.depth(limit: 0), at: [.field("child")])) {
            try Fixture.read(#"{"child":{}}"#, "t.Shapes", .init(limits: .init(depth: 0)))
        }
    }

    @Test(arguments: [
        (#"{"object":{"a":1}}"#, 2, [Google.ProtocolBuffers.JSON.Error.Step.field("object"), .key("a")]),
        (#"{"list":[1]}"#, 2, [.field("list"), .index(0)]),
        (#"{"anything":{}}"#, 2, [.field("anything")]),
        (#"{"anything":[]}"#, 2, [.field("anything")]),
        (#"{"payload":{"@type":"a/t.Child"}}"#, 2, [.field("payload")]),
        (#"{"payload":{"@type":"a/google.protobuf.Duration","value":"1s"}}"#, 2, [.field("payload")]),
    ])
    func `each level inside a well-known type counts to the depth`(json: String, depth: UInt32, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws {
        let deep = Fixture.Options(limits: .init(depth: depth))
        let shallow = Fixture.Options(limits: .init(depth: depth - 1))
        let refused = Google.ProtocolBuffers.JSON.Error(.depth(limit: depth - 1), at: path)
        let message = try Fixture.read(json, "t.Shapes", deep)
        #expect(try Fixture.write(message, deep) == json)
        #expect(throws: refused) { try Fixture.read(json, "t.Shapes", shallow) }
        #expect(Self.refusal(message, nil, shallow) == refused)
    }

    @Test
    func `a whole number is read as the standard library reads it, over its whole range`() throws {
        let spread = (0..<64).map { UInt64($0) &* 0x9e37_79b9_7f4a_7c15 >> UInt64($0) }
        for value in [0, 1, .max, .max - 1] + spread {
            #expect(try Fixture.read(#"{"uint64":"\#(value)"}"#, "t.Scalars")["uint64"] == .singular(.uint64(value)))
            let signed = Int64(bitPattern: value)
            for value in [signed, 0 &- signed, .min, .max, .min + 1] {
                #expect(try Fixture.read(#"{"int64":"\#(value)"}"#, "t.Scalars")["int64"] == .singular(.int64(value)))
            }
        }
    }
}
