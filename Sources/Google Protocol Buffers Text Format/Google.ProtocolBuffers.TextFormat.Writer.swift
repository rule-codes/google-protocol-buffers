internal import Byte
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat {

    struct Writer {

        let schema: Google.ProtocolBuffers.Schema?

        let layout: Layout

        let limits: Google.ProtocolBuffers.Limits

        private(set) var text = ""

        private var depth: UInt32 = 0

        init(schema: Google.ProtocolBuffers.Schema?, layout: Layout, limits: Google.ProtocolBuffers.Limits) {
            self.schema = schema
            self.layout = layout
            self.limits = limits
        }
    }
}

extension Google.ProtocolBuffers.TextFormat.Writer {

    private mutating func start(_ name: String) {
        switch layout {
        case .lines: text += String(repeating: "  ", count: Int(depth))
        case .line: if !text.isEmpty { text += " " }
        }
        text += name
    }

    private mutating func end() {
        if layout == .lines { text += "\n" }
    }

    private mutating func scalar(_ name: String, _ value: String) {
        start(name)
        text += ": " + value
        end()
    }

    mutating func block(_ name: String, _ write: (inout Self) throws(Google.ProtocolBuffers.Error) -> Void) throws(Google.ProtocolBuffers.Error) {
        let outer = depth
        let deeper = try limits.deeper(than: outer)
        start(name)
        text += " {"
        end()
        depth = deeper
        try write(&self)
        depth = outer
        start("}")
        end()
    }

    mutating func write(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        if try expand(message) { return }
        let extensions = Set(message.type.extensions.map(\.number))
        for (number, content) in message.contents.sorted(by: { $0.key < $1.key }) {
            if let field = message.type.field(number) {
                try write(content, field, extensions.contains(number) ? "[\(field.name)]" : Self.name(of: field))
            }
        }
        try write(message.unknown)
    }

    private mutating func write(
        _ content: Google.ProtocolBuffers.Message.Content,
        _ field: Google.ProtocolBuffers.Schema.Field,
        _ name: String
    ) throws(Google.ProtocolBuffers.Error) {
        switch content {
        case .singular(let value):
            try write(value, field.kind, name)

        case .repeated(let values):
            for value in values {
                try write(value, field.kind, name)
            }

        case .map(let entries):
            if case .map(let key) = field.cardinality {
                for (entry, value) in entries.sorted(by: { $0.key < $1.key }) {
                    try block(name) { writer throws(Google.ProtocolBuffers.Error) in
                        try writer.write(entry.value, key, "key")
                        try writer.write(value, field.kind, "value")
                    }
                }
            }
        }
    }

    private static func name(of field: Google.ProtocolBuffers.Schema.Field) -> String {
        guard let group = field.kind.group, group.lowercased() == field.name else { return field.name }
        return group
    }

    private mutating func write(
        _ value: Google.ProtocolBuffers.Message.Value,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        _ name: String
    ) throws(Google.ProtocolBuffers.Error) {
        switch value {
        case .double(let value): scalar(name, Self.real(value))
        case .float(let value): scalar(name, Self.real(value))
        case .int32(let value): scalar(name, String(value))
        case .int64(let value): scalar(name, String(value))
        case .uint32(let value): scalar(name, String(value))
        case .uint64(let value): scalar(name, String(value))
        case .bool(let value): scalar(name, String(value))
        case .string(let value): scalar(name, Self.quoted([Byte](utf8: value), keepingUnicode: true))
        case .bytes(let value): scalar(name, Self.quoted(value, keepingUnicode: false))

        case .enum(let number):
            guard case .enum(let type) = kind, let value = type.values.first(where: { $0.number == number }) else {
                return scalar(name, String(number))
            }
            scalar(name, value.name)

        case .message(let message):
            try block(name) { writer throws(Google.ProtocolBuffers.Error) in try writer.write(message) }
        }
    }

    private static func real<Real: BinaryFloatingPoint & CustomStringConvertible>(_ value: Real) -> String {
        value.isNaN ? "nan" : value.description
    }

    private static func quoted(_ bytes: [Byte], keepingUnicode: Bool) -> String {
        var quoted: [UInt8] = [UInt8(ascii: "\"")]
        for byte in bytes.lazy.map(\.bitPattern) {
            switch byte {
            case 9: quoted += "\\t".utf8
            case 10: quoted += "\\n".utf8
            case 13: quoted += "\\r".utf8
            case UInt8(ascii: "\""): quoted += "\\\"".utf8
            case UInt8(ascii: "\\"): quoted += "\\\\".utf8
            case 32..<127: quoted.append(byte)
            case 128... where keepingUnicode: quoted.append(byte)

            default:
                quoted.append(UInt8(ascii: "\\"))
                for shift in [6, 3, 0] {
                    quoted.append(UInt8(ascii: "0") | (byte >> shift) & 7)
                }
            }
        }
        quoted.append(UInt8(ascii: "\""))
        return String(decoding: quoted, as: UTF8.self)
    }
}

extension Google.ProtocolBuffers.TextFormat.Writer {

    private mutating func write(_ records: [Google.ProtocolBuffers.Record]) throws(Google.ProtocolBuffers.Error) {
        for record in records {
            let name = String(record.number.value)
            switch record.payload {
            case .varint(let value): scalar(name, String(value.uint64))
            case .i32(let value): scalar(name, Self.hexadecimal(UInt64(value), width: 8))
            case .i64(let value): scalar(name, Self.hexadecimal(value, width: 16))
            case .group(let records): try block(name) { writer throws(Google.ProtocolBuffers.Error) in try writer.write(records) }

            case .len(let bytes):
                if depth < limits.depth, let records = Self.records(bytes, limits: limits) {
                    try block(name) { writer throws(Google.ProtocolBuffers.Error) in try writer.write(records) }
                } else {
                    scalar(name, Self.quoted(bytes, keepingUnicode: false))
                }
            }
        }
    }

    private static func records(_ bytes: [Byte], limits: Google.ProtocolBuffers.Limits) -> [Google.ProtocolBuffers.Record]? {
        guard !bytes.isEmpty else { return nil }
        do throws(Google.ProtocolBuffers.Error) {
            return try Google.ProtocolBuffers.Record.records(decoding: bytes, limits: limits)
        } catch {
            return nil
        }
    }

    private static func hexadecimal(_ value: UInt64, width: Int) -> String {
        let digits = String(value, radix: 16)
        return "0x" + String(repeating: "0", count: Swift.max(0, width - digits.count)) + digits
    }
}
