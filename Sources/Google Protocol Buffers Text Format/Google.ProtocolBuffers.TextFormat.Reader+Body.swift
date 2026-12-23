internal import Byte
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Reader {

    mutating func body(
        _ message: Google.ProtocolBuffers.Message,
        until close: Unicode.Scalar?
    ) throws(Google.ProtocolBuffers.TextFormat.Error) -> Google.ProtocolBuffers.Message {
        var block = Google.ProtocolBuffers.TextFormat.Block(message: message)
        while try !isClosed(by: close) {
            try entry(into: &block)
            separator()
        }
        for (number, values) in block.repeated {
            try store(.repeated(values), at: number, in: &block.message)
        }
        for (number, entries) in block.maps {
            try store(.map(entries), at: number, in: &block.message)
        }
        return block.message
    }

    func store(
        _ content: Google.ProtocolBuffers.Message.Content,
        at number: Google.ProtocolBuffers.FieldNumber,
        in message: inout Google.ProtocolBuffers.Message
    ) throws(Google.ProtocolBuffers.TextFormat.Error) {
        do throws(Google.ProtocolBuffers.Message.Error) {
            try message.set(content, at: number)
        } catch {
            throw scanner.error(.value(field: message.type.field(number)?.name ?? "\(number.value)"))
        }
    }

    private mutating func entry(into block: inout Google.ProtocolBuffers.TextFormat.Block) throws(Google.ProtocolBuffers.TextFormat.Error) {
        scanner.skip()
        let start = scanner.offset
        let type = block.message.type
        switch try name() {
        case .field(let name):
            if let field = type.field(name) ?? group(name, in: type) {
                try value(of: field, at: start, into: &block)
            } else if type.reservedNames.contains(name) {
                try discard()
            } else {
                throw scanner.error(.field(name: name), at: start)
            }

        case .extension(let name):
            guard let field = type.extensions.first(where: { $0.name == name }) else {
                throw scanner.error(.field(name: name), at: start)
            }
            try value(of: field, at: start, into: &block)

        case .number(let digits):
            guard unknown == .allow else { throw scanner.error(.field(name: digits), at: start) }
            if let number = UInt32(digits).flatMap({ Google.ProtocolBuffers.FieldNumber(exactly: $0) }), let field = type.field(number) {
                try value(of: field, at: start, into: &block)
            } else {
                try discard()
            }

        case .any(let resource, let name):
            try expanded(resource, name, at: start, into: &block)
        }
    }

    private func group(_ name: String, in type: Google.ProtocolBuffers.Schema.Message) -> Google.ProtocolBuffers.Schema.Field? {
        type.fields.first { field in
            guard case .message(let message, .delimited) = field.kind else { return false }
            let short = message.split(separator: ".").last.map(String.init) ?? message
            return short == name && short.lowercased() == field.name
        }
    }

    private mutating func expanded(
        _ resource: String,
        _ name: String,
        at start: Int,
        into block: inout Google.ProtocolBuffers.TextFormat.Block
    ) throws(Google.ProtocolBuffers.TextFormat.Error) {
        guard block.message.type.name == Google.ProtocolBuffers.`Any`.type.name else {
            throw scanner.error(.field(name: resource), at: start)
        }
        guard !block.isExpanded, block.seen.isEmpty else { throw scanner.error(.duplicate(field: resource), at: start) }
        block.isExpanded = true
        _ = scanner.take(":")
        let empty = try empty(name)
        let message = try nested { reader, close throws(Google.ProtocolBuffers.TextFormat.Error) in try reader.body(empty, until: close) }
        let value: [Byte]
        do throws(Google.ProtocolBuffers.Error) {
            value = try message.bytes(limits: limits)
        } catch {
            guard case .required(let field) = error else { throw scanner.error(.size(limit: limits.size), at: start) }
            throw scanner.error(.required(field: field), at: start)
        }
        try store(.singular(.string(resource)), at: 1, in: &block.message)
        try store(.singular(.bytes(value)), at: 2, in: &block.message)
    }

    private mutating func value(
        of field: Google.ProtocolBuffers.Schema.Field,
        at start: Int,
        into block: inout Google.ProtocolBuffers.TextFormat.Block
    ) throws(Google.ProtocolBuffers.TextFormat.Error) {
        let isColon = scanner.take(":")
        switch field.cardinality {
        case .singular:
            guard !block.isExpanded, block.seen.insert(field.number).inserted else {
                throw scanner.error(.duplicate(field: field.name), at: start)
            }
            if let oneof = field.oneof, !block.oneofs.insert(oneof).inserted {
                throw scanner.error(.oneof(name: oneof), at: start)
            }
            try require(colon: isColon, for: field.kind)
            guard scanner.peek() != UInt8(ascii: "[") else { throw scanner.error(.list(field: field.name)) }
            let value = try value(field.kind, field: field.name)
            try store(.singular(value), at: field.number, in: &block.message)

        case .repeated:
            try require(colon: isColon, for: field.kind)
            var values = block.repeated.removeValue(forKey: field.number) ?? []
            if scanner.peek() == UInt8(ascii: "[") {
                try list { reader throws(Google.ProtocolBuffers.TextFormat.Error) in values.append(try reader.value(field.kind, field: field.name)) }
            } else {
                values.append(try value(field.kind, field: field.name))
            }
            block.repeated[field.number] = values

        case .map(let key):
            var entries = block.maps.removeValue(forKey: field.number) ?? [:]
            if scanner.peek() == UInt8(ascii: "[") {
                try list { reader throws(Google.ProtocolBuffers.TextFormat.Error) in try reader.pair(field, key, into: &entries) }
            } else {
                try pair(field, key, into: &entries)
            }
            block.maps[field.number] = entries
        }
    }

    private func require(colon: Bool, for kind: Google.ProtocolBuffers.Schema.Field.Kind) throws(Google.ProtocolBuffers.TextFormat.Error) {
        if case .message = kind { return }
        guard colon else { throw scanner.error(.syntax(expected: "':'")) }
    }
}
