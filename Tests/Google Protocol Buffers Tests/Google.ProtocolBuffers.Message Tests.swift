import Google_Protocol_Buffers
import Testing

@Suite
struct `Google.ProtocolBuffers.Message Tests` {}

extension `Google.ProtocolBuffers.Message Tests` {
    typealias Schema = Google.ProtocolBuffers.Schema
    typealias Message = Google.ProtocolBuffers.Message
    typealias Field = Google.ProtocolBuffers.Schema.Field

    static func examples() throws -> Schema {
        try Schema(messages: [
            Schema.Message(name: "Test1", fields: [Field("a", 1, .int32)]),
            Schema.Message(name: "Test2", fields: [Field("b", 2, .string)]),
            Schema.Message(name: "Test3", fields: [Field("c", 3, .message("Test1"))]),
            Schema.Message(
                name: "Test4",
                fields: [Field("d", 4, .string), Field("e", 5, .int32, .repeated(.packed))]
            ),
            Schema.Message(
                name: "Expanded",
                fields: [Field("d", 4, .string), Field("e", 5, .int32, .repeated(.expanded))]
            ),
            Schema.Message(name: "Test6", fields: [Field("g", 7, .int32, .map(key: .string))]),
        ])
    }

    static func read(_ hex: String, _ name: String, _ schema: Schema) throws -> Message {
        try Message(decoding: Fixture.bytes(hex), as: name, in: schema)
    }

    @Test
    func `the encoding document's messages`() throws {
        let schema = try Self.examples()
        var test1 = try Message("Test1", in: schema)
        #expect(try test1.bytes().isEmpty)
        try test1.set(.int32(150), at: "a")
        #expect(try Fixture.hex(test1.bytes()) == "089601")
        #expect(try Self.read("089601", "Test1", schema) == test1)

        var test2 = try Message("Test2", in: schema)
        try test2.set(.string("testing"), at: "b")
        #expect(try Fixture.hex(test2.bytes()) == "120774657374696e67")

        var test3 = try Message("Test3", in: schema)
        try test3.set(.message(test1), at: "c")
        #expect(try Fixture.hex(test3.bytes()) == "1a03089601")
        #expect(try Self.read("1a03089601", "Test3", schema) == test3)

        var test6 = try Message("Test6", in: schema)
        try test6.set(.map([.string("b"): .int32(2), .string("a"): .int32(1)]), at: "g")
        #expect(try Fixture.hex(test6.bytes()) == "3a050a016110013a050a01621002")
        #expect(try Self.read("3a050a016210023a050a01611001", "Test6", schema) == test6)
    }

    @Test(arguments: [
        ("Test4", "220568656c6c6f2a03010203"),
        ("Expanded", "220568656c6c6f280128022803"),
    ])
    func `packed, expanded and split records are read for either declaration`(name: String, hex: String) throws {
        let schema = try Self.examples()
        var message = try Message(name, in: schema)
        try message.set(.string("hello"), at: "d")
        try message.set(.repeated([.int32(1), .int32(2), .int32(3)]), at: "e")
        #expect(try Fixture.hex(message.bytes()) == hex)
        for form in [
            "220568656c6c6f2a03010203", "28012802220568656c6c6f2803", "2a020102220568656c6c6f2a0103",
        ] {
            #expect(try Self.read(form, name, schema) == message)
        }
        #expect(throws: Google.ProtocolBuffers.Error.truncated(offset: 2)) { try Self.read("2a0196", name, schema) }
    }

    @Test
    func `the bytes of another implementation are read and written`() throws {
        let schema = try Fixture.schema()
        let message = try Self.read(Fixture.full, "t.All", schema)
        #expect(message.unknown.isEmpty)
        #expect(message["d"] == .singular(.double(1.5)))
        #expect(message["i32"] == .singular(.int32(-2)))
        #expect(message["s64"] == .singular(.int64(.min)))
        #expect(message["sf32"] == .singular(.int32(-11)))
        #expect(message["open"] == .singular(.enum(7)))
        #expect(message["packed"] == .repeated([.int32(1), .int32(150), .int32(-1)]))
        #expect(message["closeds"] == .map([.int32(-4): .enum(1)]))
        #expect(message[100] == .singular(.int32(5)))
        #expect(message.member(of: "choice")?.name == "count")
        let bytes = try message.bytes()
        #expect(bytes.count == Fixture.bytes(Fixture.full).count)
        #expect(try Message(decoding: bytes, as: "t.All", in: schema) == message)
    }

    @Test
    func `the last value wins and messages merge`() throws {
        let schema = try Fixture.schema()
        #expect(try Self.read("18011802", "t.All", schema)["i32"] == .singular(.int32(2)))
        let one = "18017201618201021801a2010101ba010408011000c2010178"
        let two = "18027201628201022005a2010102ba010408011001c80107"
        var merged = try Self.read(one, "t.All", schema)
        try merged.merge(try Self.read(two, "t.All", schema))
        let joined = try Self.read(one + two, "t.All", schema)
        #expect(joined == merged)
        #expect(joined["s"] == .singular(.string("b")))
        #expect(joined["packed"] == .repeated([.int32(1), .int32(2)]))
        #expect(joined["closeds"] == .map([.int32(1): .enum(1)]))
        #expect(!joined.has("text"))
        #expect(joined["count"] == .singular(.int32(7)))
        guard case .singular(.message(let child)) = joined["child"] else {
            Issue.record("no child")
            return
        }
        #expect(child["i32"] == .singular(.int32(1)))
        #expect(child["i64"] == .singular(.int64(5)))
        let other = try Message("t.Needs", in: schema)
        #expect(throws: Message.Error.type(name: "t.Needs")) { try merged.merge(other) }
    }

    @Test
    func `unknown fields are kept and written back`() throws {
        let schema = try Self.examples()
        let hex = "08019a06024142a106010000000000000043080244"
        let message = try Self.read(hex, "Test1", schema)
        #expect(message.unknown.map(\.number) == [99, 100, 8])
        #expect(try Fixture.hex(message.bytes()) == hex)
        let mismatched = try Self.read("0a0141", "Test1", schema)
        #expect(!mismatched.has("a"))
        #expect(try Fixture.hex(mismatched.bytes()) == "0a0141")
    }

    @Test
    func `a value outside a closed enum is unknown and one outside an open enum is held`() throws {
        let schema = try Fixture.schema()
        let message = try Self.read("9001059801059202020105ba010408011005", "t.All", schema)
        #expect(message["open"] == .singular(.enum(5)))
        #expect(!message.has("closed"))
        #expect(!message.has("closeds"))
        #expect(message.unknown.map(\.number) == [19, 34, 23])
        let several = try Self.read("9202020105", "t.All", schema)
        #expect(several["several"] == .repeated([.enum(1)]))
        #expect(several.unknown == [Google.ProtocolBuffers.Record(34, .varint(Google.ProtocolBuffers.Varint(5 as Int32)))])
    }

    @Test
    func `presence and defaults`() throws {
        let schema = try Fixture.schema()
        var message = try Message("t.All", in: schema)
        #expect(message["i32"] == .singular(.int32(0)))
        #expect(message["seven"] == .singular(.int32(7)))
        #expect(message["closed"] == .singular(.enum(1)))
        #expect(message["child"] == nil)
        #expect(message["absent"] == nil)
        #expect(message["packed"] == .repeated([]))
        try message.set(.int32(0), at: "i32")
        try message.set(.int32(0), at: "implicit")
        #expect(message.has("i32"))
        #expect(!message.has("implicit"))
        #expect(try Fixture.hex(message.bytes()) == "1800")
        message.remove("i32")
        #expect(try message.bytes().isEmpty)
    }

    @Test
    func `a set value fits its field and a oneof holds one`() throws {
        let schema = try Fixture.schema()
        var message = try Message("t.All", in: schema)
        try message.set(.string("a"), at: "text")
        try message.set(.int32(0), at: "count")
        #expect(!message.has("text"))
        #expect(message.has("count"))
        #expect(throws: Message.Error.mismatch(field: "i32")) { try message.set(.string("a"), at: "i32") }
        #expect(throws: Message.Error.mismatch(field: "closed")) { try message.set(.enum(9), at: "closed") }
        #expect(throws: Message.Error.mismatch(field: "packed")) { try message.set(.int32(1), at: "packed") }
        #expect(throws: Message.Error.name("absent")) { try message.set(.int32(1), at: "absent") }
        #expect(throws: Message.Error.number(99)) { try message.set(.int32(1), at: 99) }
        #expect(throws: Google.ProtocolBuffers.Error.type(name: "Absent")) { try Message("Absent", in: schema) }
    }

    @Test
    func `map keys are told apart by their bytes`() throws {
        let schema = try Self.examples()
        let message = try Self.read("3a060a02c3a910013a070a0365cc811002", "Test6", schema)
        #expect(message["g"] == .map([.string("\u{e9}"): .int32(1), .string("e\u{301}"): .int32(2)]))
        #expect(try Fixture.hex(message.bytes()) == "3a070a0365cc8110023a060a02c3a91001")
        #expect(try Self.read("3a00", "Test6", schema)["g"] == .map([.string(""): .int32(0)]))
    }

    @Test
    func `map keys of different kinds are ordered by their kind`() {
        let keys: [Google.ProtocolBuffers.Message.MapKey] = [.string(""), .bool(false), .uint64(0), .uint32(0), .int64(0), .int32(9)]
        #expect(keys.sorted() == keys.reversed())
    }

    @Test
    func `a string is checked where its field asks for it`() throws {
        let schema = try Fixture.schema()
        #expect(throws: Google.ProtocolBuffers.Error.utf8(field: "s")) { try Self.read("7201ff", "t.All", schema) }
        let loose = try Self.read("e20101ff", "t.All", schema)
        #expect(!loose.has("loose"))
        #expect(try Fixture.hex(loose.bytes()) == "e20101ff")
    }

    @Test
    func `a required field is asked for at every depth`() throws {
        let schema = try Fixture.schema()
        #expect(throws: Google.ProtocolBuffers.Error.required(field: "id")) { try Self.read("", "t.Needs", schema) }
        #expect(throws: Google.ProtocolBuffers.Error.required(field: "next.id")) { try Self.read("08011200", "t.Needs", schema) }
        var partial = try Message("t.Needs", in: schema)
        try partial.merge(decoding: Fixture.bytes("1200"), in: schema)
        #expect(partial.missing == ["id", "next.id"])
        #expect(throws: Google.ProtocolBuffers.Error.required(field: "id")) { try partial.bytes() }
    }

    @Test
    func `depth and size are limited in both directions`() throws {
        let schema = try Fixture.schema()
        let limits = Google.ProtocolBuffers.Limits(depth: 2, size: 20)
        let deep = Fixture.bytes("820106820103820100")
        #expect(throws: Google.ProtocolBuffers.Error.depth(limit: 2)) {
            try Message(decoding: deep, as: "t.All", in: schema, limits: limits)
        }
        let message = try Message(decoding: deep, as: "t.All", in: schema)
        #expect(throws: Google.ProtocolBuffers.Error.depth(limit: 2)) { try message.bytes(limits: limits) }
        #expect(try message.bytes() == deep)
        #expect(throws: Google.ProtocolBuffers.Error.size(limit: 8)) { try message.bytes(limits: Google.ProtocolBuffers.Limits(size: 8)) }
        #expect(throws: Google.ProtocolBuffers.Error.depth(limit: 2)) {
            try Message(decoding: Fixture.bytes("8b018b018b018c018c018c01"), as: "t.All", in: schema, limits: limits)
        }
    }

    @Test
    func `values are equal within one kind only`() {
        typealias Value = Message.Value
        let one: [Value] = [
            .double(1), .float(1), .int32(1), .int64(1), .uint32(1), .uint64(1), .bool(true), .string("1"), .bytes(Fixture.bytes("01")), .enum(1),
            .message(Google.ProtocolBuffers.Empty().message),
        ]
        let two: [Value] = [
            .double(2), .float(2), .int32(2), .int64(2), .uint32(2), .uint64(2), .bool(false), .string("2"), .bytes(Fixture.bytes("02")), .enum(2),
            .message(Google.ProtocolBuffers.FieldMask().message),
        ]
        let all = one + two
        #expect(Set(all + all).count == 22)
        for (index, value) in all.enumerated() {
            #expect(all.firstIndex(of: value) == index)
        }
    }

    @Test
    func `a map is written in the order of its keys, for every kind of key`() throws {
        let kinds: [(Field.Kind, [Message.MapKey], String)] = [
            (.int32, [.int32(-1), .int32(2), .int32(10)], "0a0d08ffffffffffffffffff0110010a04080210010a04080a1001"),
            (.int64, [.int64(-1), .int64(2), .int64(10)], "0a0d08ffffffffffffffffff0110010a04080210010a04080a1001"),
            (.uint32, [.uint32(1), .uint32(2), .uint32(.max)], "0a04080110010a04080210010a0808ffffffff0f1001"),
            (.uint64, [.uint64(1), .uint64(2), .uint64(300)], "0a04080110010a04080210010a0508ac021001"),
            (.bool, [.bool(false), .bool(true)], "0a04080010010a0408011001"),
            (.string, [.string("a"), .string("ab"), .string("b")], "0a050a016110010a060a02616210010a050a01621001"),
        ]
        for (kind, keys, hex) in kinds {
            let schema = try Schema(messages: [Schema.Message(name: "M", fields: [Field("m", 1, .int32, .map(key: kind))])])
            var message = try Message("M", in: schema)
            try message.set(.map(Dictionary(keys.map { ($0, .int32(1)) }) { $1 }), at: "m")
            #expect(try Fixture.hex(message.bytes()) == hex)
            #expect(try Self.read(hex, "M", schema) == message)
        }
        #expect(Message.MapKey(.double(1)) == nil)
        #expect(!(Message.MapKey.bool(true) < .bool(true)))
        #expect(!(Message.MapKey.bool(false) < .bool(false)))
        #expect(!(Message.MapKey.int32(1) < .int32(1)))
        #expect(!(Message.MapKey.int64(1) < .int64(1)))
        #expect(!(Message.MapKey.uint32(1) < .uint32(1)))
        #expect(!(Message.MapKey.uint64(1) < .uint64(1)))
    }

    @Test
    func `a record of another wire type is unknown for a repeated field and a map, and a map entry drops what it does not name`() throws {
        let schema = try Self.examples()
        for (name, hex) in [("Test4", "2d01000000"), ("Test6", "3801")] {
            let message = try Self.read(hex, name, schema)
            #expect(message.contents.isEmpty)
            #expect(try Fixture.hex(message.bytes()) == hex)
        }
        #expect(try Self.read("3a070a016118051002", "Test6", schema)["g"] == .map([.string("a"): .int32(2)]))
    }

    @Test
    func `a message merges with one of the same fields only`() throws {
        let small = try Schema(messages: [Schema.Message(name: "M", fields: [Field("a", 1, .int32)])])
        let large = try Schema(messages: [Schema.Message(name: "M", fields: [Field("a", 1, .int32), Field("b", 2, .int32)])])
        var message = try Message("M", in: small)
        let other = try Self.read("08011002", "M", large)
        #expect(throws: Message.Error.type(name: "M")) { try message.merge(other) }
    }

    @Test
    func `an absent name is not there`() throws {
        var message = try Self.read("089601", "Test1", Self.examples())
        #expect(!message.has("absent"))
        message.remove("absent")
        #expect(message.has("a"))
    }

    @Test
    func `the zero of an enum is its first value, or 0 where it has none`() throws {
        let some = Schema.Enum(name: "S", type: .closed, values: [.init("A", 3), .init("B", 1)])
        let none = Schema.Enum(name: "N", type: .open, values: [])
        let schema = try Schema(messages: [Schema.Message(name: "M", fields: [Field("s", 1, .enum(some)), Field("n", 2, .enum(none))])])
        let message = try Message("M", in: schema)
        #expect(message["s"] == .singular(.enum(3)))
        #expect(message["n"] == .singular(.enum(0)))
    }

    @Test
    func `a field and an enum deep in the limit are written and one deeper is refused`() throws {
        let schema = try Schema(messages: [
            Schema.Message(name: "M", fields: [Field("c", 1, .message("M")), Field("g", 2, .message("M", .delimited)), Field("m", 3, .message("M"), .map(key: .bool))])
        ])
        let limits = Google.ProtocolBuffers.Limits(depth: 1)
        for (hex, fits) in [("0a00", true), ("0a020a00", false), ("1314", true), ("13131414", false), ("1a0408011200", false)] {
            let message = try Self.read(hex, "M", schema)
            if fits {
                #expect(try Fixture.hex(message.bytes(limits: limits)) == hex)
                #expect(try Message(decoding: Fixture.bytes(hex), as: "M", in: schema, limits: limits) == message)
            } else {
                #expect(throws: Google.ProtocolBuffers.Error.depth(limit: 1)) { try message.bytes(limits: limits) }
                #expect(throws: Google.ProtocolBuffers.Error.depth(limit: 1)) {
                    try Message(decoding: Fixture.bytes(hex), as: "M", in: schema, limits: limits)
                }
            }
        }
        #expect(try Fixture.hex(Self.read("1a0408011200", "M", schema).bytes(limits: Google.ProtocolBuffers.Limits(depth: 2))) == "1a0408011200")
    }

    @Test
    func `a merge appends the unknown fields of the other`() throws {
        let schema = try Self.examples()
        var message = try Self.read("08014001", "Test1", schema)
        try message.merge(try Self.read("08024802", "Test1", schema))
        #expect(try Fixture.hex(message.bytes()) == "080240014802")
    }
}
