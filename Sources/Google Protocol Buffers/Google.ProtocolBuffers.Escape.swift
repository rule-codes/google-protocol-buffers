package import Byte
internal import Google

extension Google.ProtocolBuffers {

    package enum Escape {}
}

extension Google.ProtocolBuffers.Escape {

    package static func isOctal(_ byte: UInt8) -> Bool {
        switch byte {
        case UInt8(ascii: "0")...UInt8(ascii: "7"): true
        default: false
        }
    }

    package static func decoded(_ rest: inout ArraySlice<UInt8>) -> [Byte]? {
        guard let letter = rest.popFirst() else { return nil }
        let unit: UInt8
        switch letter {
        case UInt8(ascii: "a"): unit = 7
        case UInt8(ascii: "b"): unit = 8
        case UInt8(ascii: "f"): unit = 12
        case UInt8(ascii: "n"): unit = 10
        case UInt8(ascii: "r"): unit = 13
        case UInt8(ascii: "t"): unit = 9
        case UInt8(ascii: "v"): unit = 11
        case UInt8(ascii: "?"), UInt8(ascii: "\\"), UInt8(ascii: "'"), UInt8(ascii: "\""): unit = letter

        case UInt8(ascii: "0")...UInt8(ascii: "7"):
            var digits = [letter]
            while digits.count < 3, let next = rest.first, isOctal(next) {
                digits.append(rest.removeFirst())
            }
            guard let octet = UInt8(String(decoding: digits, as: UTF8.self), radix: 8) else { return nil }
            unit = octet

        case UInt8(ascii: "x"):
            var digits: [UInt8] = []
            while digits.count < 2, let next = rest.first, Character(Unicode.Scalar(next)).isHexDigit {
                digits.append(rest.removeFirst())
            }
            guard let octet = UInt8(String(decoding: digits, as: UTF8.self), radix: 16) else { return nil }
            unit = octet

        case UInt8(ascii: "u"), UInt8(ascii: "U"):
            let count = letter == UInt8(ascii: "u") ? 4 : 8
            let digits = rest.prefix(count)
            guard
                digits.count == count,
                digits.allSatisfy({ Character(Unicode.Scalar($0)).isHexDigit }),
                let code = UInt32(String(decoding: digits, as: UTF8.self), radix: 16),
                let scalar = Unicode.Scalar(code)
            else { return nil }
            rest = rest.dropFirst(count)
            return [Byte](utf8: String(scalar))

        default:
            return nil
        }
        return [Byte(bitPattern: unit)]
    }
}
