internal import Byte
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Scanner {

    var isAtString: Bool {
        byte() == UInt8(ascii: "\"") || byte() == UInt8(ascii: "'")
    }

    mutating func string() throws(Google.ProtocolBuffers.TextFormat.Error) -> [Byte] {
        skip()
        guard isAtString else { throw error(.syntax(expected: "a string")) }
        var value: [Byte] = []
        repeat {
            try part(into: &value)
            skip()
        } while isAtString
        return value
    }

    private mutating func part(into value: inout [Byte]) throws(Google.ProtocolBuffers.TextFormat.Error) {
        let quote = byte()
        advance()
        while let next = byte(), next != 10 {
            advance()
            if next == quote { return }
            if next == UInt8(ascii: "\\") {
                try escape(into: &value)
            } else {
                value.append(Byte(bitPattern: next))
            }
        }
        throw error(.syntax(expected: "the closing quote"))
    }

    private mutating func escape(into value: inout [Byte]) throws(Google.ProtocolBuffers.TextFormat.Error) {
        let longest = 9
        var rest = ArraySlice(input[offset...].prefix(longest).map(\.bitPattern))
        let count = rest.count
        guard let decoded = Google.ProtocolBuffers.Escape.decoded(&rest) else { throw error(.escape, at: offset - 1) }
        value.append(contentsOf: decoded)
        advance(count - rest.count)
    }
}
