import Google_Protocol_Buffers
import Testing

@Suite
struct `Google.ProtocolBuffers.Reader Tests` {}

extension `Google.ProtocolBuffers.Reader Tests` {
    static func error(_ hex: String, _ limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()) -> Google.ProtocolBuffers.Error? {
        #expect(throws: Google.ProtocolBuffers.Error.self) {
            try Google.ProtocolBuffers.Record.records(decoding: Fixture.bytes(hex), limits: limits)
        }
    }

    @Test
    func `malformed bytes are typed errors at their offset`() {
        #expect(Self.error("08") == .truncated(offset: 1))
        #expect(Self.error("0896") == .truncated(offset: 1))
        #expect(Self.error("08ffffffffffffffffffff01") == .varint(offset: 1))
        #expect(Self.error("08012d0000") == .truncated(offset: 3))
        #expect(Self.error("12036162") == .truncated(offset: 1))
        #expect(Self.error("080106") == .tag(offset: 2))
        #expect(Self.error("00") == .tag(offset: 0))
        #expect(Self.error("43") == .truncated(offset: 1))
        #expect(Self.error("433c") == .group(offset: 1))
        #expect(Self.error("44") == .group(offset: 1))
    }

    @Test
    func `readers are equal at the same offset only`() throws {
        var read = try Google.ProtocolBuffers.Reader(Fixture.bytes("0101"))
        var same = read
        #expect(read == same)
        _ = try read.varint()
        #expect(read != same)
        #expect(try read != Google.ProtocolBuffers.Reader(Fixture.bytes("01")))
        _ = try same.varint()
        #expect(Set([read, same]).count == 1)
    }

    @Test
    func `depth and size are limited`() throws {
        let limits = Google.ProtocolBuffers.Limits(depth: 2, size: 8)
        #expect(Self.error("0b0b0b0c0c0c", limits) == .depth(limit: 2))
        #expect(try Google.ProtocolBuffers.Record.records(decoding: Fixture.bytes("0b0b0c0c"), limits: limits).count == 1)
        #expect(Self.error("080108010801080108", limits) == .size(limit: 8))
        #expect(Self.error("1209", limits) == .size(limit: 8))
        #expect(Self.error("12ffffffff0f") == .size(limit: 0x7fff_ffff))
    }

    @Test
    func `the size limit is the last size that is taken`() throws {
        let limits = Google.ProtocolBuffers.Limits(size: 4)
        #expect(try Google.ProtocolBuffers.Record.records(decoding: Fixture.bytes("08010801"), limits: limits).count == 2)
        #expect(Self.error("0801080108", limits) == .size(limit: 4))
        #expect(Self.error("1204", limits) == .truncated(offset: 1))
        #expect(Self.error("1205", limits) == .size(limit: 4))
    }
}
