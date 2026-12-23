internal import Byte
internal import Google

extension Google.ProtocolBuffers.Schema.Field.Kind {

    func value(_ text: String) -> Google.ProtocolBuffers.Message.Value? {
        switch self {
        case .double: Double(text).map { .double($0) }
        case .float: Float(text).map { .float($0) }
        case .int32, .sint32, .sfixed32: Int32(text).map { .int32($0) }
        case .int64, .sint64, .sfixed64: Int64(text).map { .int64($0) }
        case .uint32, .fixed32: UInt32(text).map { .uint32($0) }
        case .uint64, .fixed64: UInt64(text).map { .uint64($0) }
        case .bool: Bool(text).map { .bool($0) }
        case .string: .string(text)
        case .bytes: Self.unescaped(text).map { .bytes($0) }
        case .enum(let type): type.values.first { $0.name == text }.map { .enum($0.number) }
        case .message: nil
        }
    }

    private static func unescaped(_ text: String) -> [Byte]? {
        var bytes: [Byte] = []
        var rest = text.utf8[...]
        while let unit = rest.popFirst() {
            guard unit == UInt8(ascii: "\\") else {
                bytes.append(Byte(bitPattern: unit))
                continue
            }
            guard let escape = rest.popFirst() else { return nil }
            switch escape {
            case UInt8(ascii: "n"): bytes.append(Byte(bitPattern: 10))
            case UInt8(ascii: "r"): bytes.append(Byte(bitPattern: 13))
            case UInt8(ascii: "t"): bytes.append(Byte(bitPattern: 9))

            case UInt8(ascii: "\""), UInt8(ascii: "'"), UInt8(ascii: "\\"):
                bytes.append(Byte(bitPattern: escape))

            case UInt8(ascii: "0")...UInt8(ascii: "3"):
                let digits = rest.prefix(2)
                guard
                    digits.count == 2,
                    let value = UInt8(Substring(digits), radix: 8)
                else { return nil }
                rest.removeFirst(2)
                bytes.append(Byte(bitPattern: (escape - UInt8(ascii: "0")) << 6 | value))

            default: return nil
            }
        }
        return bytes
    }
}
