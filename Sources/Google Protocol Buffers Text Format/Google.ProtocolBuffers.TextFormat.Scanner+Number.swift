internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Scanner {

    mutating func number() throws(Google.ProtocolBuffers.TextFormat.Error) -> Google.ProtocolBuffers.TextFormat.Number {
        skip()
        guard isAtNumber else { throw error(.syntax(expected: "a number")) }
        let number = try token()
        if let next = byte(), Self.isLetter(next) || Self.isDigit(next) {
            throw error(.syntax(expected: "a separator after the number"))
        }
        return number
    }

    private mutating func token() throws(Google.ProtocolBuffers.TextFormat.Error) -> Google.ProtocolBuffers.TextFormat.Number {
        let start = offset
        if byte() == UInt8(ascii: "0"), let next = byte(1) {
            if next | 0x20 == UInt8(ascii: "x") {
                advance(2)
                let digits = offset
                guard take(while: Self.isHexadecimal) > 0 else { throw error(.syntax(expected: "a hexadecimal digit")) }
                return .hexadecimal(text(from: digits))
            }
            if Self.isDigit(next) {
                advance()
                take(while: Self.isOctal)
                return .octal(text(from: start))
            }
        }
        var isFloat = false
        take(while: Self.isDigit)
        if byte() == UInt8(ascii: ".") {
            advance()
            take(while: Self.isDigit)
            isFloat = true
        }
        if exponent() { isFloat = true }
        let digits = text(from: start)
        if let suffix = byte(), suffix | 0x20 == UInt8(ascii: "f") {
            advance()
            isFloat = true
        }
        return isFloat ? .float(digits) : .decimal(digits)
    }

    private mutating func exponent() -> Bool {
        guard let mark = byte(), mark | 0x20 == UInt8(ascii: "e"), let next = byte(1) else { return false }
        let signed = next == UInt8(ascii: "+") || next == UInt8(ascii: "-")
        guard let digit = byte(signed ? 2 : 1), Self.isDigit(digit) else { return false }
        advance(signed ? 2 : 1)
        take(while: Self.isDigit)
        return true
    }
}
