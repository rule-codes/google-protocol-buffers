import Google_Protocol_Buffers
import Testing

@Suite
struct `Google.ProtocolBuffers.Stream Tests` {}

extension `Google.ProtocolBuffers.Stream Tests` {
    @Test
    func `messages stand behind their length`() throws {
        let schema = try Google.ProtocolBuffers.Schema(
            messages: [Google.ProtocolBuffers.Schema.Message(name: "Test1", fields: [Google.ProtocolBuffers.Schema.Field("a", 1, .int32)])]
        )
        var message = try Google.ProtocolBuffers.Message("Test1", in: schema)
        let empty = try message.delimited()
        try message.set(.int32(150), at: "a")
        let bytes = try message.delimited() + empty + message.delimited()
        #expect(Fixture.hex(bytes) == "030896010003089601")

        var stream = Google.ProtocolBuffers.Stream()
        var bodies: [String] = []
        for byte in bytes {
            stream.append([byte])
            while let body = try stream.next() {
                bodies.append(Fixture.hex(body))
            }
        }
        try stream.finish()
        #expect(bodies == ["089601", "", "089601"])
    }

    @Test
    func `streams are equal at the same offset only`() throws {
        var read = Google.ProtocolBuffers.Stream()
        read.append(Fixture.bytes("010803"))
        var same = read
        #expect(read == same)
        _ = try read.next()
        var short = Google.ProtocolBuffers.Stream()
        short.append(Fixture.bytes("03"))
        #expect(read != same)
        #expect(read != short)
        _ = try same.next()
        #expect(Set([read, same]).count == 1)
    }

    @Test
    func `a stream refuses an end inside a message and a length over the limit`() throws {
        var stream = Google.ProtocolBuffers.Stream(limits: Google.ProtocolBuffers.Limits(size: 4))
        stream.append(Fixture.bytes("0308"))
        #expect(try stream.next() == nil)
        #expect(throws: Google.ProtocolBuffers.Error.truncated(offset: 0)) { try stream.finish() }
        var large = Google.ProtocolBuffers.Stream(limits: Google.ProtocolBuffers.Limits(size: 4))
        large.append(Fixture.bytes("05"))
        #expect(throws: Google.ProtocolBuffers.Error.size(limit: 4)) { try large.next() }
    }

    @Test
    func `a length that is no varint is refused at its offset`() throws {
        var stream = Google.ProtocolBuffers.Stream()
        stream.append(Fixture.bytes("0101ffffffffffffffffffff01"))
        #expect(try stream.next() == Fixture.bytes("01"))
        #expect(throws: Google.ProtocolBuffers.Error.varint(offset: 2)) { try stream.next() }
    }

    @Test
    func `a message as long as the limit is taken`() throws {
        var stream = Google.ProtocolBuffers.Stream(limits: Google.ProtocolBuffers.Limits(size: 2))
        stream.append(Fixture.bytes("02010203"))
        #expect(try stream.next() == Fixture.bytes("0102"))
        #expect(throws: Google.ProtocolBuffers.Error.size(limit: 2)) { try stream.next() }
    }
}
