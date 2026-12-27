public import Byte
public import Google

extension Google.ProtocolBuffers.Message {

    public func bytes(limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()) throws(Google.ProtocolBuffers.Error) -> [Byte] {
        if let field = missing.first { throw .required(field: field) }
        var writer = Google.ProtocolBuffers.Writer()
        try write(into: &writer, depth: 0, limits: limits)
        try limits.check(size: writer.bytes.count)
        return writer.bytes
    }

    public func delimited(limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()) throws(Google.ProtocolBuffers.Error) -> [Byte] {
        var writer = Google.ProtocolBuffers.Writer()
        writer.len(try bytes(limits: limits))
        return writer.bytes
    }
}

extension Google.ProtocolBuffers.Message {

    private func write(into writer: inout Google.ProtocolBuffers.Writer, depth: UInt32, limits: Google.ProtocolBuffers.Limits) throws(Google.ProtocolBuffers.Error) {
        for (number, content) in contents.sorted(by: { $0.key < $1.key }) {
            if let field = type.field(number) {
                try Self.write(content, field, into: &writer, depth: depth, limits: limits)
            }
        }
        for record in unknown {
            writer.record(record)
        }
    }

    private static func write(
        _ content: Content,
        _ field: Google.ProtocolBuffers.Schema.Field,
        into writer: inout Google.ProtocolBuffers.Writer,
        depth: UInt32,
        limits: Google.ProtocolBuffers.Limits
    ) throws(Google.ProtocolBuffers.Error) {
        let number = field.number
        switch content {
        case .singular(let value):
            try write(value, field.kind, at: number, into: &writer, depth: depth, limits: limits)

        case .repeated(let values):
            if field.cardinality == .repeated(.packed), field.kind.isPackable {
                var packed = Google.ProtocolBuffers.Writer()
                for payload in values.lazy.compactMap(field.kind.payload) {
                    packed.payload(payload)
                }
                writer.tag(Google.ProtocolBuffers.Tag(number, .len))
                writer.len(packed.bytes)
            } else {
                for value in values {
                    try write(value, field.kind, at: number, into: &writer, depth: depth, limits: limits)
                }
            }

        case .map(let entries):
            if case .map(let kind) = field.cardinality {
                let deeper = try limits.deeper(than: depth)
                for (key, value) in entries.sorted(by: { $0.key < $1.key }) {
                    var entry = Google.ProtocolBuffers.Writer()
                    try write(key.value, kind, at: 1, into: &entry, depth: deeper, limits: limits)
                    try write(value, field.kind, at: 2, into: &entry, depth: deeper, limits: limits)
                    writer.tag(Google.ProtocolBuffers.Tag(number, .len))
                    writer.len(entry.bytes)
                }
            }
        }
    }

    private static func write(
        _ value: Value,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        at number: Google.ProtocolBuffers.FieldNumber,
        into writer: inout Google.ProtocolBuffers.Writer,
        depth: UInt32,
        limits: Google.ProtocolBuffers.Limits
    ) throws(Google.ProtocolBuffers.Error) {
        if case .message(let message) = value {
            let deeper = try limits.deeper(than: depth)
            writer.tag(Google.ProtocolBuffers.Tag(number, kind.wireType))
            if kind.wireType == .sgroup {
                try message.write(into: &writer, depth: deeper, limits: limits)
                writer.tag(Google.ProtocolBuffers.Tag(number, .egroup))
            } else {
                var nested = Google.ProtocolBuffers.Writer()
                try message.write(into: &nested, depth: deeper, limits: limits)
                writer.len(nested.bytes)
            }
        } else if let payload = kind.payload(of: value) {
            writer.tag(Google.ProtocolBuffers.Tag(number, payload.wireType))
            writer.payload(payload)
        }
    }
}
