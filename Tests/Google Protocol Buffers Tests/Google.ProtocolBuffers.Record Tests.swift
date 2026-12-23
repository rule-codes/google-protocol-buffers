import Google_Protocol_Buffers
import Testing

@Suite
struct `Google.ProtocolBuffers.Record Tests` {}

extension `Google.ProtocolBuffers.Record Tests` {
    typealias Record = Google.ProtocolBuffers.Record

    static func hex(_ records: [Record]) -> String {
        var writer = Google.ProtocolBuffers.Writer()
        for record in records {
            writer.record(record)
        }
        return Fixture.hex(writer.bytes)
    }

    static let examples: [(String, [Record])] = [
        ("089601", [Record(1, .varint(Google.ProtocolBuffers.Varint(150 as Int32)))]),
        ("120774657374696e67", [Record(2, .len([Byte](utf8: "testing")))]),
        ("1a03089601", [Record(3, .len(Fixture.bytes("089601")))]),
        ("296666666666663940", [Record(5, .i64((25.4 as Double).bitPattern))]),
        ("31c800000000000000", [Record(6, .i64(200))]),
        ("2d3333cb41", [Record(5, .i32((25.4 as Float).bitPattern))]),
        ("35c8000000", [Record(6, .i32(200))]),
        (
            "4308021a03666f6f44",
            [Record(8, .group([Record(1, .varint(Google.ProtocolBuffers.Varint(2 as Int32))), Record(3, .len([Byte](utf8: "foo")))]))]
        ),
    ]

    @Test(arguments: examples)
    func `each wire type is read and written`(hex: String, records: [Record]) throws {
        #expect(try Record.records(decoding: Fixture.bytes(hex)) == records)
        #expect(Self.hex(records) == hex)
    }

    @Test
    func `a tag holds a field number and a wire type`() {
        #expect(Google.ProtocolBuffers.Tag(encoded: 0x08) == Google.ProtocolBuffers.Tag(1, .varint))
        #expect(Google.ProtocolBuffers.Tag(2, .len).encoded == 0x12)
        #expect(Google.ProtocolBuffers.Tag(.maximum, .i32).encoded == 0xffff_fffd)
        #expect(Google.ProtocolBuffers.Tag(encoded: 0x07) == nil)
        #expect(Google.ProtocolBuffers.Tag(encoded: 0x0e) == nil)
        #expect(Google.ProtocolBuffers.Tag(encoded: 0x02) == nil)
        #expect(Google.ProtocolBuffers.FieldNumber(exactly: 0) == nil)
        #expect(Google.ProtocolBuffers.FieldNumber(exactly: 0x2000_0000) == nil)
    }
}
