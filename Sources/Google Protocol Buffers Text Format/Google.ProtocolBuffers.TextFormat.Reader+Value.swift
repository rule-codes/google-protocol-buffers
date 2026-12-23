internal import Byte
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Reader {

    mutating func value(
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        field: String
    ) throws(Google.ProtocolBuffers.TextFormat.Error) -> Google.ProtocolBuffers.Message.Value {
        scanner.skip()
        switch kind {
        case .message(let name, _):
            let empty = try empty(name)
            return .message(try nested { reader, close throws(Google.ProtocolBuffers.TextFormat.Error) in try reader.body(empty, until: close) })

        case .string:
            let start = scanner.offset
            let bytes = try scanner.string()
            guard let text = String(validating: bytes.lazy.map(\.bitPattern), as: UTF8.self) else {
                throw scanner.error(.utf8, at: start)
            }
            return .string(text)

        case .bytes:
            return .bytes(try scanner.string())

        case .double:
            return .double(try real(Double.self, field: field))

        case .float:
            return .float(try real(Float.self, field: field))

        case .bool:
            return .bool(try flag(field: field))

        case .int32, .sint32, .sfixed32:
            return .int32(try integer(Int32.self, field: field))

        case .int64, .sint64, .sfixed64:
            return .int64(try integer(Int64.self, field: field))

        case .uint32, .fixed32:
            return .uint32(try integer(UInt32.self, field: field))

        case .uint64, .fixed64:
            return .uint64(try integer(UInt64.self, field: field))

        case .enum(let type):
            return .enum(try choice(type, field: field))
        }
    }

    private mutating func integer<Integer: FixedWidthInteger>(_: Integer.Type, field: String) throws(Google.ProtocolBuffers.TextFormat.Error) -> Integer {
        let start = scanner.offset
        let isNegative = scanner.take("-")
        guard !isNegative || Integer.isSigned else { throw scanner.error(.value(field: field), at: start) }
        let magnitude: UInt64?
        switch try scanner.number() {
        case .decimal(let digits): magnitude = UInt64(digits)
        case .octal(let digits): magnitude = UInt64(digits, radix: 8)
        case .hexadecimal(let digits): magnitude = UInt64(digits, radix: 16)
        case .float: throw scanner.error(.value(field: field), at: start)
        }
        let limit = UInt64(Integer.max) + (isNegative ? 1 : 0)
        guard let magnitude, magnitude <= limit else { throw scanner.error(.range(field: field), at: start) }
        return Integer(truncatingIfNeeded: isNegative ? 0 &- magnitude : magnitude)
    }

    private mutating func real<Real: BinaryFloatingPoint & LosslessStringConvertible>(
        _: Real.Type,
        field: String
    ) throws(Google.ProtocolBuffers.TextFormat.Error) -> Real {
        let start = scanner.offset
        let isNegative = scanner.take("-")
        scanner.skip()
        let magnitude: Real
        if scanner.isAtIdentifier {
            switch try scanner.identifier().lowercased() {
            case "inf", "infinity": magnitude = .infinity
            case "nan": magnitude = .nan
            default: throw scanner.error(.value(field: field), at: start)
            }
        } else {
            switch try scanner.number() {
            case .decimal(let digits), .float(let digits):
                guard let value = Real(digits) else { throw scanner.error(.value(field: field), at: start) }
                magnitude = value

            case .octal, .hexadecimal:
                throw scanner.error(.value(field: field), at: start)
            }
        }
        return isNegative ? -magnitude : magnitude
    }

    private mutating func flag(field: String) throws(Google.ProtocolBuffers.TextFormat.Error) -> Bool {
        let start = scanner.offset
        if scanner.isAtIdentifier {
            switch try scanner.identifier() {
            case "true", "True", "t": return true
            case "false", "False", "f": return false
            default: throw scanner.error(.value(field: field), at: start)
            }
        }
        switch try integer(UInt64.self, field: field) {
        case 0: return false
        case 1: return true
        default: throw scanner.error(.range(field: field), at: start)
        }
    }

    private mutating func choice(_ type: Google.ProtocolBuffers.Schema.Enum, field: String) throws(Google.ProtocolBuffers.TextFormat.Error) -> Int32 {
        let start = scanner.offset
        if scanner.isAtIdentifier {
            let name = try scanner.identifier()
            guard let value = type.values.first(where: { $0.name == name }) else {
                throw scanner.error(.value(field: field), at: start)
            }
            return value.number
        }
        let number = try integer(Int32.self, field: field)
        guard type.holds(number) else { throw scanner.error(.value(field: field), at: start) }
        return number
    }
}
