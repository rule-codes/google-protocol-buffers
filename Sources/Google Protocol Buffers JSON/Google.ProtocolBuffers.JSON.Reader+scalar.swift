internal import Google_Protocol_Buffers
internal import IETF_RFC_4648
internal import IETF_RFC_8259

extension Google.ProtocolBuffers.JSON.Reader {

    func scalar(
        _ json: IETF.RFC.`8259`.Value,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        path: [Google.ProtocolBuffers.JSON.Error.Step]
    ) throws(Google.ProtocolBuffers.JSON.Error) -> Google.ProtocolBuffers.Message.Value {
        switch kind {
        case .int32, .sint32, .sfixed32:
            return .int32(try integer(try numeral(json, path: path), path: path))

        case .int64, .sint64, .sfixed64:
            return .int64(try integer(try numeral(json, path: path), path: path))

        case .uint32, .fixed32:
            return .uint32(try integer(try numeral(json, path: path), path: path))

        case .uint64, .fixed64:
            return .uint64(try integer(try numeral(json, path: path), path: path))

        case .double:
            return .double(try floating(json, path: path))

        case .float:
            return .float(try floating(json, path: path))

        case .bool:
            guard case .bool(let value) = json else { throw Google.ProtocolBuffers.JSON.Error(.expected(.bool), at: path) }
            return .bool(value)

        case .string:
            return .string(try string(json, path: path))

        case .bytes:
            return .bytes(try bytes(try string(json, path: path), path: path))

        case .message, .enum:
            throw Google.ProtocolBuffers.JSON.Error(.expected(.object), at: path)
        }
    }

    private func numeral(_ json: IETF.RFC.`8259`.Value, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) -> String {
        switch json {
        case .number(let number): number.original.string
        case .string(let string): string
        default: throw Google.ProtocolBuffers.JSON.Error(.expected(.number), at: path)
        }
    }

    private func floating<Value: BinaryFloatingPoint & LosslessStringConvertible>(
        _ json: IETF.RFC.`8259`.Value,
        path: [Google.ProtocolBuffers.JSON.Error.Step]
    ) throws(Google.ProtocolBuffers.JSON.Error) -> Value {
        if case .string(let string) = json {
            switch string {
            case "NaN": return .nan
            case "Infinity": return .infinity
            case "-Infinity": return -.infinity
            default: break
            }
        }
        let text = try numeral(json, path: path)
        guard Google.ProtocolBuffers.JSON.Integer.isNumber(text), let value = Value(text) else {
            throw Google.ProtocolBuffers.JSON.Error(.number, at: path)
        }
        guard value.isFinite else { throw Google.ProtocolBuffers.JSON.Error(.range, at: path) }
        return value
    }

    private func bytes(_ text: String, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) -> [Byte] {
        let strictness = IETF.RFC.`4648`.Strictness(rejectWhitespace: true, rejectNonzeroTrailingBits: false)
        let isURL = text.utf8.contains(UInt8(ascii: "-")) || text.utf8.contains(UInt8(ascii: "_"))
        let decoded =
            isURL
            ? IETF.RFC.`4648`.Base64.URL.decode(text, strictness: strictness)
            : IETF.RFC.`4648`.Base64.decode(text, strictness: strictness, padding: .optional)
        guard let decoded else { throw Google.ProtocolBuffers.JSON.Error(.format, at: path) }
        return decoded
    }
}
