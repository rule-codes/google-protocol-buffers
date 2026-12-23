internal import Byte
internal import Google_Protocol_Buffers
internal import Text

extension Google.ProtocolBuffers.TextFormat {

    struct Scanner {

        let input: [Byte]

        private(set) var offset = 0

        init(_ input: [Byte]) {
            self.input = input
        }
    }
}

extension Google.ProtocolBuffers.TextFormat.Scanner {

    func error(_ reason: Google.ProtocolBuffers.TextFormat.Error.Reason, at position: Int? = nil) -> Google.ProtocolBuffers.TextFormat.Error {
        let map = Text.Line.Map(scanning: input)
        return Google.ProtocolBuffers.TextFormat.Error(reason, at: map.location(for: Text.Position(_unchecked: Ordinal(UInt(position ?? offset)))))
    }

    func validate() throws(Google.ProtocolBuffers.TextFormat.Error) {
        var units = input.lazy.map(\.bitPattern).makeIterator()
        var decoder = UTF8()
        var position = 0
        while true {
            switch decoder.decode(&units) {
            case .scalarValue(let scalar):
                guard scalar.value != 0 else { throw error(.syntax(expected: "a character other than NUL"), at: position) }
                position += UTF8.width(scalar)

            case .emptyInput:
                return

            case .error:
                throw error(.utf8, at: position)
            }
        }
    }

    func byte(_ ahead: Int = 0) -> UInt8? {
        let index = offset + ahead
        return index < input.count ? input[index].bitPattern : nil
    }

    mutating func advance(_ count: Int = 1) {
        offset += count
    }

    mutating func skip() {
        while let next = byte() {
            switch next {
            case 9...13, UInt8(ascii: " "):
                advance()

            case UInt8(ascii: "#"):
                while let next = byte(), next != 10 { advance() }

            default:
                return
            }
        }
    }

    mutating func peek() -> UInt8? {
        skip()
        return byte()
    }

    mutating func take(_ character: Unicode.Scalar) -> Bool {
        guard peek() == UInt8(ascii: character) else { return false }
        advance()
        return true
    }

    mutating func expect(_ character: Unicode.Scalar) throws(Google.ProtocolBuffers.TextFormat.Error) {
        guard take(character) else { throw error(.syntax(expected: "'\(character)'")) }
    }

    var isAtIdentifier: Bool {
        byte().map(Self.isLetter) ?? false
    }

    var isAtNumber: Bool {
        guard let first = byte() else { return false }
        if Self.isDigit(first) { return true }
        return first == UInt8(ascii: ".") && (byte(1).map(Self.isDigit) ?? false)
    }

    func text(from start: Int) -> String {
        String(decoding: input[start..<offset].lazy.map(\.bitPattern), as: UTF8.self)
    }

    mutating func identifier() throws(Google.ProtocolBuffers.TextFormat.Error) -> String {
        skip()
        guard isAtIdentifier else { throw error(.syntax(expected: "an identifier")) }
        let start = offset
        take(while: { Self.isLetter($0) || Self.isDigit($0) })
        return text(from: start)
    }

    @discardableResult
    mutating func take(while matches: (UInt8) -> Bool) -> Int {
        let start = offset
        while let next = byte(), matches(next) { advance() }
        return offset - start
    }

    static func isDigit(_ byte: UInt8) -> Bool {
        UInt8(ascii: "0")...UInt8(ascii: "9") ~= byte
    }

    static func isOctal(_ byte: UInt8) -> Bool {
        UInt8(ascii: "0")...UInt8(ascii: "7") ~= byte
    }

    static func isHexadecimal(_ byte: UInt8) -> Bool {
        isDigit(byte) || UInt8(ascii: "a")...UInt8(ascii: "f") ~= byte | 0x20
    }

    static func isLetter(_ byte: UInt8) -> Bool {
        UInt8(ascii: "a")...UInt8(ascii: "z") ~= byte | 0x20 || byte == UInt8(ascii: "_")
    }
}
