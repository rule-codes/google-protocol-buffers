import Google_Protocol_Buffers
import Google_Protocol_Buffers_Test_Support
import Testing

@Suite
struct `Google.ProtocolBuffers.Laws Tests` {

    struct Half: Google.ProtocolBuffers.WellKnown {
        static var type: Google.ProtocolBuffers.Schema.Message { Google.ProtocolBuffers.Wrapper<Int64>.type }

        var value: Int64

        init(value: Int64) { self.value = value }

        init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) { value = 0 }

        var message: Google.ProtocolBuffers.Message { Google.ProtocolBuffers.Wrapper(value).message }
    }

    struct Loose: Google.ProtocolBuffers.Wrappable {
        static var wrapperName: String { "google.protobuf.Int64Value" }

        static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .int64 }

        init() {}

        init?(wrapped value: Google.ProtocolBuffers.Message.Value) {}

        var wrapped: Google.ProtocolBuffers.Message.Value { .int32(1) }
    }

    struct Unknown: Google.ProtocolBuffers.Wrappable {
        static var wrapperName: String { "example.Unknown" }

        static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .bool }

        init() {}

        init?(wrapped value: Google.ProtocolBuffers.Message.Value) { guard value == .bool(true) else { return nil } }

        var wrapped: Google.ProtocolBuffers.Message.Value { .bool(true) }
    }

    static func check<Value: Google.ProtocolBuffers.WellKnown>(_ values: Value...) {
        for value in values {
            #expect(Google.ProtocolBuffers.Laws.message(of: value))
            #expect(Google.ProtocolBuffers.Laws.bytes(of: value))
        }
        let other = Google.ProtocolBuffers.Empty().message
        if Value.type != other.type { #expect(Google.ProtocolBuffers.Laws.refusal(of: other, by: Value.self)) }
    }

    static func check<Value: Google.ProtocolBuffers.Wrappable>(wrapping values: Value...) {
        #expect(Google.ProtocolBuffers.Laws.kind(of: Value.self))
        for value in values {
            #expect(Google.ProtocolBuffers.Laws.wrapping(value))
            check(Google.ProtocolBuffers.Wrapper(value))
        }
    }

    @Test
    func `each well-known type obeys the laws of a well-known type`() throws {
        Self.check(try #require(Google.ProtocolBuffers.Duration(seconds: -1, nanoseconds: -2)), try #require(Google.ProtocolBuffers.Duration(seconds: 0)))
        Self.check(try #require(Google.ProtocolBuffers.Timestamp(seconds: 1, nanoseconds: 2)), try #require(Google.ProtocolBuffers.Timestamp(seconds: 0)))
        Self.check(Google.ProtocolBuffers.`Any`(resourceName: "/a", value: Fixture.bytes("01")), Google.ProtocolBuffers.`Any`(resourceName: "", value: []))
        Self.check(Google.ProtocolBuffers.FieldMask(["a.b", "c"]), Google.ProtocolBuffers.FieldMask())
        Self.check(["a": .list([.string("b"), .null]), "c": .struct([:])] as Google.ProtocolBuffers.Struct, [:])
        Self.check([.bool(false), .number(0)] as Google.ProtocolBuffers.ListValue, [])
        Self.check(Google.ProtocolBuffers.Value.null, .number(0), .string(""), .bool(false), .struct([:]), .list([]))
        Self.check(Google.ProtocolBuffers.Empty())
        #expect(Google.ProtocolBuffers.Laws.refusal(of: Google.ProtocolBuffers.FieldMask().message, by: Google.ProtocolBuffers.Empty.self))
    }

    @Test
    func `each wrappable type obeys the laws of a wrappable type`() {
        Self.check(wrapping: 0 as Double, -1.5, .infinity)
        Self.check(wrapping: 0 as Float, -1.5, .greatestFiniteMagnitude)
        Self.check(wrapping: Int32.min, 0, .max)
        Self.check(wrapping: Int64.min, 0, .max)
        Self.check(wrapping: UInt32.min, .max)
        Self.check(wrapping: UInt64.min, .max)
        Self.check(wrapping: false, true)
        Self.check(wrapping: "", "é")
        Self.check(wrapping: Fixture.bytes(""), Fixture.bytes("00ff"))
    }

    @Test
    func `a type that reads another value or takes any message breaks the laws of a well-known type`() {
        #expect(Google.ProtocolBuffers.Laws.message(of: Half(value: 0)))
        #expect(!Google.ProtocolBuffers.Laws.message(of: Half(value: 1)))
        #expect(!Google.ProtocolBuffers.Laws.bytes(of: Half(value: 1)))
        #expect(!Google.ProtocolBuffers.Laws.refusal(of: Google.ProtocolBuffers.Empty().message, by: Half.self))
    }

    @Test
    func `a type that wraps another kind or names no wrapper breaks the laws of a wrappable type`() {
        #expect(!Google.ProtocolBuffers.Laws.wrapping(Loose()))
        #expect(!Google.ProtocolBuffers.Laws.kind(of: Loose.self))
        #expect(!Google.ProtocolBuffers.Laws.wrapping(Unknown()))
        #expect(!Google.ProtocolBuffers.Laws.kind(of: Unknown.self))
    }
}
