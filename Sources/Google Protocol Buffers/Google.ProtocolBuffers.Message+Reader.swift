public import Byte
public import Google

extension Google.ProtocolBuffers.Message {

    public init(
        decoding bytes: [Byte],
        as name: String,
        in schema: Google.ProtocolBuffers.Schema,
        limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
    ) throws(Google.ProtocolBuffers.Error) {
        try self.init(name, in: schema)
        try merge(decoding: bytes, in: schema, limits: limits)
        if let field = missing.first { throw .required(field: field) }
    }

    public mutating func merge(
        decoding bytes: [Byte],
        in schema: Google.ProtocolBuffers.Schema,
        limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
    ) throws(Google.ProtocolBuffers.Error) {
        var reader = try Google.ProtocolBuffers.Reader(bytes, limits: limits)
        try merge(&reader, in: schema)
    }

    public mutating func merge(_ other: Self) throws(Error) {
        guard type == other.type else { throw .type(name: other.type.name) }
        for (number, content) in other.contents {
            guard let field = type.field(number) else { continue }
            switch (contents[number], content) {
            case (.singular(.message(var message)), .singular(.message(let next))):
                try message.merge(next)
                contents[number] = .singular(.message(message))

            case (.repeated(let values), .repeated(let next)):
                contents[number] = .repeated(values + next)

            case (.map(let entries), .map(let next)):
                contents[number] = .map(entries.merging(next) { $1 })

            default:
                store(content, at: field)
            }
        }
        unknown.append(contentsOf: other.unknown)
    }
}

extension Google.ProtocolBuffers.Message {

    private mutating func merge(_ reader: inout Google.ProtocolBuffers.Reader, in schema: Google.ProtocolBuffers.Schema) throws(Google.ProtocolBuffers.Error) {
        while let tag = try reader.tag() {
            try merge(tag, &reader, in: schema)
        }
    }

    private mutating func merge(
        _ tag: Google.ProtocolBuffers.Tag,
        _ reader: inout Google.ProtocolBuffers.Reader,
        in schema: Google.ProtocolBuffers.Schema
    ) throws(Google.ProtocolBuffers.Error) {
        guard let field = type.field(tag.number) else { return try keep(tag, &reader) }
        switch field.cardinality {
        case .singular:
            guard tag.wireType == field.kind.wireType else { return try keep(tag, &reader) }
            if case .message(let name, _) = field.kind {
                var message = if let held = self.message(field.number) { held } else { try Self(name, in: schema) }
                try message.fill(tag, &reader, in: schema)
                store(.singular(.message(message)), at: field)
            } else if let value = try scalar(field, tag, &reader) {
                store(.singular(value), at: field)
            }

        case .repeated:
            if tag.wireType == field.kind.wireType {
                if case .message(let name, _) = field.kind {
                    var message = try Self(name, in: schema)
                    try message.fill(tag, &reader, in: schema)
                    append(.message(message), to: field)
                } else if let value = try scalar(field, tag, &reader) {
                    append(value, to: field)
                }
            } else if tag.wireType == .len, field.kind.isPackable {
                let element = Google.ProtocolBuffers.Tag(field.number, field.kind.wireType)
                var packed = Google.ProtocolBuffers.Reader(try reader.len(), limits: reader.limits, depth: reader.depth)
                while !packed.isAtEnd {
                    if let value = try scalar(field, element, &packed) { append(value, to: field) }
                }
            } else {
                try keep(tag, &reader)
            }

        case .map(let key):
            guard tag.wireType == .len else { return try keep(tag, &reader) }
            var entry = try reader.message()
            let body = entry.input
            if let (key, value) = try Self.entry(field, key, &entry, in: schema) {
                contents[field.number, default: .map([:])].insert(value, for: key)
            } else {
                unknown.append(Google.ProtocolBuffers.Record(field.number, .len(Array(body))))
            }
        }
    }

    private mutating func fill(
        _ tag: Google.ProtocolBuffers.Tag,
        _ reader: inout Google.ProtocolBuffers.Reader,
        in schema: Google.ProtocolBuffers.Schema
    ) throws(Google.ProtocolBuffers.Error) {
        if tag.wireType == .sgroup {
            try reader.group(tag.number) { inner, reader throws(Google.ProtocolBuffers.Error) in
                try merge(inner, &reader, in: schema)
            }
        } else {
            var nested = try reader.message()
            try merge(&nested, in: schema)
        }
    }

    private mutating func scalar(
        _ field: Google.ProtocolBuffers.Schema.Field,
        _ tag: Google.ProtocolBuffers.Tag,
        _ reader: inout Google.ProtocolBuffers.Reader
    ) throws(Google.ProtocolBuffers.Error) -> Value? {
        let payload = try reader.payload(of: tag)
        if let value = try field.kind.value(of: payload, field: field.name) { return value }
        unknown.append(Google.ProtocolBuffers.Record(tag.number, payload))
        return nil
    }

    private mutating func append(_ value: Value, to field: Google.ProtocolBuffers.Schema.Field) {
        contents[field.number, default: .repeated([])].append(value)
    }

    private mutating func keep(_ tag: Google.ProtocolBuffers.Tag, _ reader: inout Google.ProtocolBuffers.Reader) throws(Google.ProtocolBuffers.Error) {
        unknown.append(Google.ProtocolBuffers.Record(tag.number, try reader.payload(of: tag)))
    }

    private static func entry(
        _ field: Google.ProtocolBuffers.Schema.Field,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        _ reader: inout Google.ProtocolBuffers.Reader,
        in schema: Google.ProtocolBuffers.Schema
    ) throws(Google.ProtocolBuffers.Error) -> (MapKey, Value)? {
        var key = kind.zero
        var value = field.kind.zero
        if case .message(let name, _) = field.kind { value = .message(try Self(name, in: schema)) }
        while let tag = try reader.tag() {
            switch tag {
            case Google.ProtocolBuffers.Tag(1, kind.wireType):
                key = try kind.value(of: try reader.payload(of: tag), field: field.name)

            case Google.ProtocolBuffers.Tag(2, field.kind.wireType):
                if case .message(var message) = value {
                    try message.fill(tag, &reader, in: schema)
                    value = .message(message)
                } else {
                    value = try field.kind.value(of: try reader.payload(of: tag), field: field.name)
                }

            default:
                _ = try reader.payload(of: tag)
            }
        }
        guard let key = key.flatMap(MapKey.init), let value else { return nil }
        return (key, value)
    }
}
