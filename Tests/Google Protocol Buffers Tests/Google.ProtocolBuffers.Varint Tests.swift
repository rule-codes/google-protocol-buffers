import Google_Protocol_Buffers
import Testing

@Suite
struct `Google.ProtocolBuffers.Varint Tests` {}

extension `Google.ProtocolBuffers.Varint Tests` {
    static func hex(_ varint: Google.ProtocolBuffers.Varint) -> String {
        var writer = Google.ProtocolBuffers.Writer()
        writer.varint(varint)
        return Fixture.hex(writer.bytes)
    }

    @Test
    func `the encoding document's integers`() throws {
        #expect(Self.hex(Google.ProtocolBuffers.Varint(1 as Int32)) == "01")
        #expect(Self.hex(Google.ProtocolBuffers.Varint(150 as Int32)) == "9601")
        #expect(Self.hex(Google.ProtocolBuffers.Varint(-2 as Int32)) == "feffffffffffffffff01")
        #expect(Self.hex(Google.ProtocolBuffers.Varint(-2 as Int64)) == "feffffffffffffffff01")
        #expect(Google.ProtocolBuffers.Varint(zigZag: -500 as Int32) == Google.ProtocolBuffers.Varint(999 as UInt32))
        var reader = try Google.ProtocolBuffers.Reader(Fixture.bytes("9601"))
        #expect(try reader.varint().int32 == 150)
    }

    @Test(
        arguments: [
            (0, 0), (-1, 1), (1, 2), (-2, 3), (0x7fff_ffff, 0xffff_fffe), (-0x8000_0000, 0xffff_ffff),
        ] as [(Int32, UInt64)]
    )
    func `ZigZag of the encoding document`(value: Int32, encoded: UInt64) {
        #expect(Google.ProtocolBuffers.Varint(zigZag: value).uint64 == encoded)
        #expect(Google.ProtocolBuffers.Varint(encoded).sint32 == value)
        #expect(Google.ProtocolBuffers.Varint(zigZag: Int64(value)).uint64 == encoded)
        #expect(Google.ProtocolBuffers.Varint(encoded).sint64 == Int64(value))
    }

    @Test
    func `the ends of 64 bits`() {
        #expect(Google.ProtocolBuffers.Varint(zigZag: Int64.min).uint64 == .max)
        #expect(Google.ProtocolBuffers.Varint(UInt64.max).sint64 == .min)
        #expect(Self.hex(Google.ProtocolBuffers.Varint(UInt64.max)) == "ffffffffffffffffff01")
        #expect(Google.ProtocolBuffers.Varint(1 << 33 as UInt64).bool)
        #expect(Google.ProtocolBuffers.Varint(1 << 33 | 5 as UInt64).int32 == 5)
    }

    @Test
    func `the count is the length of the encoding`() {
        for shift in 0..<64 {
            for value in [1 << shift, (1 << shift) - 1, UInt64.max >> shift] as [UInt64] {
                let varint = Google.ProtocolBuffers.Varint(value)
                #expect(varint.count == Self.hex(varint).utf8.count / 2)
            }
        }
        #expect(Google.ProtocolBuffers.Varint(-1 as Int32).count == 10)
    }
}
