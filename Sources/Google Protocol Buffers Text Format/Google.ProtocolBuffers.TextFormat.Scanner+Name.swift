internal import ASCII
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Scanner {

    mutating func bracketed() throws(Google.ProtocolBuffers.TextFormat.Error) -> String {
        try expect("[")
        var name: [UInt8] = []
        while let next = peek(), next != UInt8(ascii: "]") {
            if next == UInt8(ascii: "%") {
                guard
                    let high = byte(1), ASCII.Classification.isHexDigit(high),
                    let low = byte(2), ASCII.Classification.isHexDigit(low)
                else { throw error(.syntax(expected: "two hexadecimal digits after '%'")) }
                name += [next, high, low]
                advance()
                advance()
                advance()
            } else {
                guard Self.isName(next) else { throw error(.syntax(expected: "']'")) }
                name.append(next)
                advance()
            }
        }
        try expect("]")
        return String(decoding: name, as: UTF8.self)
    }

    static func isName(_ byte: UInt8) -> Bool {
        isLetter(byte) || ASCII.Classification.isDigit(byte) || "-.~!$&()*+,;=/".utf8.contains(byte)
    }

    static func isTypeName(_ name: some StringProtocol) -> Bool {
        name.split(separator: ".", omittingEmptySubsequences: false).allSatisfy { part in
            guard let first = part.utf8.first, isLetter(first) else { return false }
            return part.utf8.allSatisfy { isLetter($0) || ASCII.Classification.isDigit($0) }
        }
    }
}
