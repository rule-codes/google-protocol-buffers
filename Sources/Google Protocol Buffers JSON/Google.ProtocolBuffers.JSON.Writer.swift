internal import Google_Protocol_Buffers
internal import IETF_RFC_4648
internal import IETF_RFC_8259

extension Google.ProtocolBuffers.JSON {

    struct Writer {

        let schema: Google.ProtocolBuffers.Schema

        let options: Options
    }
}

extension Google.ProtocolBuffers.JSON.Writer {

    typealias Members = [(key: String, value: IETF.RFC.`8259`.Value)]

    static func object(_ members: Members) -> IETF.RFC.`8259`.Value {
        .object(IETF.RFC.`8259`.Object(members))
    }

    func check(depth: UInt32, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) {
        guard depth <= options.limits.depth else { throw Google.ProtocolBuffers.JSON.Error(.depth(limit: options.limits.depth), at: path) }
    }

    func message(_ message: Google.ProtocolBuffers.Message, path: [Google.ProtocolBuffers.JSON.Error.Step], depth: UInt32) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Value {
        try check(depth: depth, path: path)
        if let special = Google.ProtocolBuffers.JSON.Special(message.type.name) {
            return try write(special, message, path: path, depth: depth)
        }
        return Self.object(try members(message, path: path, depth: depth))
    }

    func members(_ message: Google.ProtocolBuffers.Message, path: [Google.ProtocolBuffers.JSON.Error.Step], depth: UInt32) throws(Google.ProtocolBuffers.JSON.Error) -> Members {
        var members: Members = []
        for (fields, isExtension) in [(message.type.fields, false), (message.type.extensions, true)] {
            for field in fields {
                guard message.has(field.number) || printsDefault(field),
                    let content = message[field.number]
                else { continue }
                let key =
                    options.printsDeclaredNames && !isExtension
                    ? field.name
                    : Google.ProtocolBuffers.JSON.Name.key(field, isExtension: isExtension)
                let value = try document(content, field.kind, path: path + [.field(key)], depth: depth)
                members.append((key: key, value: value))
            }
        }
        return members
    }

    private func printsDefault(_ field: Google.ProtocolBuffers.Schema.Field) -> Bool {
        guard options.printsDefaults else { return false }
        return switch field.cardinality {
        case .singular(let presence): presence == .implicit
        case .repeated, .map: true
        }
    }

    private func document(
        _ content: Google.ProtocolBuffers.Message.Content,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Value {
        switch content {
        case .singular(let value):
            return try element(value, kind, path: path, depth: depth)

        case .repeated(let values):
            var items: [IETF.RFC.`8259`.Value] = []
            for (index, value) in values.enumerated() {
                items.append(try element(value, kind, path: path + [.index(index)], depth: depth))
            }
            return .array(IETF.RFC.`8259`.Array(items))

        case .map(let entries):
            var members: Members = []
            for (key, value) in entries.sorted(by: { $0.key < $1.key }) {
                let name = Self.name(key)
                members.append((key: name, value: try element(value, kind, path: path + [.key(name)], depth: depth)))
            }
            return Self.object(members)
        }
    }

    private static func name(_ key: Google.ProtocolBuffers.Message.MapKey) -> String {
        switch key {
        case .int32(let value): String(value)
        case .int64(let value): String(value)
        case .uint32(let value): String(value)
        case .uint64(let value): String(value)
        case .bool(let value): String(value)
        case .string(let value): value
        }
    }

    func element(
        _ value: Google.ProtocolBuffers.Message.Value,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Value {
        switch value {
        case .double(let value):
            return Self.floating(value, String(value))

        case .float(let value):
            return Self.floating(Double(value), String(value))

        case .int32(let value):
            return .number(IETF.RFC.`8259`.Number(value))

        case .uint32(let value):
            return .number(IETF.RFC.`8259`.Number(value))

        case .int64(let value):
            return .string(String(value))

        case .uint64(let value):
            return .string(String(value))

        case .bool(let value):
            return .bool(value)

        case .string(let value):
            return .string(value)

        case .bytes(let value):
            return .string(IETF.RFC.`4648`.Base64.Bytes(bytes: value).text)

        case .enum(let number):
            guard case .enum(let type) = kind else { throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path) }
            if type.name == Google.ProtocolBuffers.JSON.Special.nullValue { return .null }
            if !options.printsEnumNumbers, let named = type.values.first(where: { $0.number == number }) {
                return .string(named.name)
            }
            return .number(IETF.RFC.`8259`.Number(number))

        case .message(let value):
            return try message(value, path: path, depth: depth + 1)
        }
    }

    static func floating(_ value: Double, _ shortest: String) -> IETF.RFC.`8259`.Value {
        let text = shortest.hasSuffix(".0") && shortest != "-0.0" ? String(shortest.dropLast(2)) : shortest
        guard let number = IETF.RFC.`8259`.Number.Original(utf8: text).flatMap(IETF.RFC.`8259`.Number.init) else {
            if value.isNaN { return .string("NaN") }
            return .string(value < 0 ? "-Infinity" : "Infinity")
        }
        return .number(number)
    }
}
