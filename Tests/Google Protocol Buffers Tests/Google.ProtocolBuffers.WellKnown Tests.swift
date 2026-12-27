import Google_Protocol_Buffers
import Testing

@Suite
struct `Google.ProtocolBuffers.WellKnown Tests` {}

extension `Google.ProtocolBuffers.WellKnown Tests` {
    static func check<Value: Google.ProtocolBuffers.WellKnown>(_ value: Value, _ hex: String) throws {
        #expect(try Fixture.hex(value.bytes()) == hex)
        #expect(try Value(decoding: Fixture.bytes(hex)) == value)
    }

    @Test
    func `Duration and Timestamp hold only what the document allows`() throws {
        try Self.check(#require(Google.ProtocolBuffers.Timestamp(seconds: 1, nanoseconds: 2)), "08011002")
        try Self.check(#require(Google.ProtocolBuffers.Duration(seconds: -1, nanoseconds: -2)), "08ffffffffffffffffff0110feffffffffffffffff01")
        #expect(Google.ProtocolBuffers.Timestamp(seconds: 0, nanoseconds: -1) == nil)
        #expect(Google.ProtocolBuffers.Timestamp(seconds: 253_402_300_800) == nil)
        #expect(Google.ProtocolBuffers.Duration(seconds: 1, nanoseconds: -1) == nil)
        #expect(Google.ProtocolBuffers.Duration(seconds: 315_576_000_001) == nil)
        #expect(Google.ProtocolBuffers.Duration(.milliseconds(-1500)) == Google.ProtocolBuffers.Duration(seconds: -1, nanoseconds: -500_000_000))
        #expect(Google.ProtocolBuffers.Duration(seconds: 1, nanoseconds: 5)?.duration == .seconds(1) + .nanoseconds(5))
        #expect(throws: Google.ProtocolBuffers.Error.value(type: "google.protobuf.Timestamp")) {
            try Google.ProtocolBuffers.Timestamp(decoding: Fixture.bytes("10ffffffffffffffffff01"))
        }
    }

    @Test
    func `Duration and Timestamp are ordered by seconds, then by nanoseconds`() throws {
        let durations = try [(1, 0), (0, 2), (0, 1)].map { try #require(Google.ProtocolBuffers.Duration(seconds: $0.0, nanoseconds: Int32($0.1))) }
        #expect(durations.sorted() == durations.reversed())
        let timestamps = try [(1, 0), (0, 2), (0, 1)].map { try #require(Google.ProtocolBuffers.Timestamp(seconds: $0.0, nanoseconds: Int32($0.1))) }
        #expect(timestamps.sorted() == timestamps.reversed())
    }

    @Test
    func `a Struct literal that names a key twice keeps the last value`() {
        let written = Google.ProtocolBuffers.Struct(dictionaryLiteral: ("a", .number(1)), ("a", .number(2)))
        #expect(written == ["a": .number(2)])
    }

    @Test
    func `Struct, Value and ListValue`() throws {
        try Self.check(Google.ProtocolBuffers.Value.null, "0800")
        try Self.check(Google.ProtocolBuffers.Value.number(0), "110000000000000000")
        try Self.check(Google.ProtocolBuffers.Value.bool(false), "2000")
        try Self.check(
            ["a": .list([.string("b"), .null]), "c": .struct([:])] as Google.ProtocolBuffers.Struct,
            "0a100a0161120b32090a031a01620a0208000a070a016312022a00"
        )
        #expect(throws: Google.ProtocolBuffers.Error.value(type: "google.protobuf.Value")) { try Google.ProtocolBuffers.Value(decoding: []) }
    }

    @Test
    func `Any packs and unpacks a message`() throws {
        let duration = try #require(Google.ProtocolBuffers.Duration(seconds: 3))
        let any = try Google.ProtocolBuffers.`Any`(packing: duration.message)
        #expect(any.resourceName == "type.googleapis.com/google.protobuf.Duration")
        #expect(any.typeName == "google.protobuf.Duration")
        #expect(try Google.ProtocolBuffers.Duration(any.unpacked(in: .wellKnown)) == duration)
        try Self.check(Google.ProtocolBuffers.`Any`(resourceName: "/a", value: Fixture.bytes("01")), "0a022f61120101")
        #expect(throws: Google.ProtocolBuffers.Error.type(name: "a")) {
            try Google.ProtocolBuffers.`Any`(resourceName: "a", value: []).unpacked(in: .wellKnown)
        }
    }

    @Test
    func `the wrappers, FieldMask and Empty`() throws {
        try Self.check(Google.ProtocolBuffers.Wrapper(1.5), "09000000000000f83f")
        try Self.check(Google.ProtocolBuffers.Wrapper(1.5 as Float), "0d0000c03f")
        try Self.check(Google.ProtocolBuffers.Wrapper(-1 as Int64), "08ffffffffffffffffff01")
        try Self.check(Google.ProtocolBuffers.Wrapper(1 as UInt64), "0801")
        try Self.check(Google.ProtocolBuffers.Wrapper(-1 as Int32), "08ffffffffffffffffff01")
        try Self.check(Google.ProtocolBuffers.Wrapper(0 as UInt32), "")
        try Self.check(Google.ProtocolBuffers.Wrapper(true), "0801")
        try Self.check(Google.ProtocolBuffers.Wrapper("a"), "0a0161")
        try Self.check(Google.ProtocolBuffers.Wrapper(Fixture.bytes("ff")), "0a01ff")
        try Self.check(Google.ProtocolBuffers.FieldMask(["a.b", "c"]), "0a03612e620a0163")
        try Self.check(Google.ProtocolBuffers.Empty(), "")
        let empty = Google.ProtocolBuffers.Empty().message
        #expect(throws: Google.ProtocolBuffers.Error.type(name: "google.protobuf.Empty")) { try Google.ProtocolBuffers.FieldMask(empty) }
    }
}
