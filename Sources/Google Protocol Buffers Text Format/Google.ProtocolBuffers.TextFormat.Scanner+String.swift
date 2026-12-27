internal import Byte
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Scanner {

    var isAtString: Bool {
        byte() == UInt8(ascii: "\"") || byte() == UInt8(ascii: "'")
    }

    mutating func string() throws(Google.ProtocolBuffers.TextFormat.Error) -> [Byte] {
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
            let start = offset
            advance()
            if next == quote { return }
            if next == UInt8(ascii: "\\") {
                try escape(from: start, into: &value)
            } else {
                value.append(Byte(bitPattern: next))
            }
        }
        throw error(.syntax(expected: "the closing quote"))
    }

    private mutating func escape(from start: Int, into value: inout [Byte]) throws(Google.ProtocolBuffers.TextFormat.Error) {
        let longest = 9
        let units = input.dropFirst(offset).prefix(longest).map(\.bitPattern)
        var rest = ArraySlice(units)
        guard let decoded = Google.ProtocolBuffers.Escape.decoded(&rest) else { throw error(.escape, at: start) }
        value.append(contentsOf: decoded)
        for _ in stride(from: rest.count, to: units.count, by: 1) { advance() }
    }
}
