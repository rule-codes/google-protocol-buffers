internal import Google_Protocol_Buffers
internal import IETF_RFC_8259

extension Google.ProtocolBuffers.JSON {

    struct Reader {

        let schema: Google.ProtocolBuffers.Schema

        let options: Options
    }
}

extension Google.ProtocolBuffers.JSON.Reader {

    func empty(_ name: String, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) -> Google.ProtocolBuffers.Message {
        let holder = schema.messages[name] == nil ? Google.ProtocolBuffers.Schema.wellKnown : schema
        do throws(Google.ProtocolBuffers.Error) {
            return try Google.ProtocolBuffers.Message(name, in: holder)
        } catch {
            throw Google.ProtocolBuffers.JSON.Error(.type(name: name), at: path)
        }
    }

    func put(
        _ content: Google.ProtocolBuffers.Message.Content,
        _ number: Google.ProtocolBuffers.FieldNumber,
        into message: inout Google.ProtocolBuffers.Message,
        path: [Google.ProtocolBuffers.JSON.Error.Step]
    ) throws(Google.ProtocolBuffers.JSON.Error) {
        do throws(Google.ProtocolBuffers.Message.Error) {
            try message.set(content, at: number)
        } catch {
            throw Google.ProtocolBuffers.JSON.Error(.type(name: message.type.name), at: path)
        }
    }

    func check(depth: UInt32, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) {
        guard depth <= options.limits.depth else { throw Google.ProtocolBuffers.JSON.Error(.depth(limit: options.limits.depth), at: path) }
    }

    func object(_ json: IETF.RFC.`8259`.Value, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Object {
        guard case .object(let object) = json else { throw Google.ProtocolBuffers.JSON.Error(.expected(.object), at: path) }
        return object
    }

    func array(_ json: IETF.RFC.`8259`.Value, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Array {
        guard case .array(let array) = json else { throw Google.ProtocolBuffers.JSON.Error(.expected(.array), at: path) }
        return array
    }

    func string(_ json: IETF.RFC.`8259`.Value, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) -> String {
        guard case .string(let string) = json else { throw Google.ProtocolBuffers.JSON.Error(.expected(.string), at: path) }
        return string
    }

    func message(
        _ json: IETF.RFC.`8259`.Value,
        named name: String,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) -> Google.ProtocolBuffers.Message {
        try check(depth: depth, path: path)
        var message = try empty(name, path: path)
        guard let special = Google.ProtocolBuffers.JSON.Special(name) else {
            try fields(try object(json, path: path), into: &message, path: path, depth: depth)
            return message
        }
        try read(special, json, into: &message, path: path, depth: depth)
        return message
    }

    func fields(
        _ object: IETF.RFC.`8259`.Object,
        into message: inout Google.ProtocolBuffers.Message,
        ignoring ignored: String? = nil,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) {
        var names: [String: Google.ProtocolBuffers.Schema.Field] = [:]
        for field in message.type.fields {
            names[field.name] = field
        }
        for field in message.type.fields {
            names[Google.ProtocolBuffers.JSON.Name.key(field, isExtension: false)] = field
        }
        for field in message.type.extensions {
            names[Google.ProtocolBuffers.JSON.Name.key(field, isExtension: true)] = field
        }
        for (key, value) in object where key != ignored {
            guard let field = names[key] else {
                guard options.unknown == .skip else { throw Google.ProtocolBuffers.JSON.Error(.field(name: key), at: path) }
                continue
            }
            try read(value, field, into: &message, path: path + [.field(key)], depth: depth)
        }
    }

    private func isSingular(_ field: Google.ProtocolBuffers.Schema.Field) -> Bool {
        if case .singular = field.cardinality { true } else { false }
    }

    private func keepsNull(_ kind: Google.ProtocolBuffers.Schema.Field.Kind) -> Bool {
        switch kind {
        case .message(let name, _): name == Google.ProtocolBuffers.JSON.Special.valueName
        case .enum(let type): type.name == Google.ProtocolBuffers.JSON.Special.nullValue
        default: false
        }
    }

    private func read(
        _ json: IETF.RFC.`8259`.Value,
        _ field: Google.ProtocolBuffers.Schema.Field,
        into message: inout Google.ProtocolBuffers.Message,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) {
        if json == .null, !(isSingular(field) && keepsNull(field.kind)) {
            message.remove(field.number)
            return
        }
        switch field.cardinality {
        case .singular:
            guard let value = try element(json, field.kind, path: path, depth: depth) else { return }
            try put(.singular(value), field.number, into: &message, path: path)

        case .repeated:
            var values: [Google.ProtocolBuffers.Message.Value] = []
            for (index, item) in try array(json, path: path).enumerated() {
                if let value = try element(item, field.kind, path: path + [.index(index)], depth: depth) {
                    values.append(value)
                }
            }
            try put(.repeated(values), field.number, into: &message, path: path)

        case .map(let kind):
            var entries: [Google.ProtocolBuffers.Message.MapKey: Google.ProtocolBuffers.Message.Value] = [:]
            for (name, item) in try object(json, path: path) {
                let inner = path + [.key(name)]
                let key = try key(name, kind, path: inner)
                entries[key] = try element(item, field.kind, path: inner, depth: depth)
            }
            try put(.map(entries), field.number, into: &message, path: path)
        }
    }

    private func key(
        _ name: String,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        path: [Google.ProtocolBuffers.JSON.Error.Step]
    ) throws(Google.ProtocolBuffers.JSON.Error) -> Google.ProtocolBuffers.Message.MapKey {
        switch kind {
        case .string:
            return .string(name)

        case .bool:
            guard name == "true" || name == "false" else { throw Google.ProtocolBuffers.JSON.Error(.format, at: path) }
            return .bool(name == "true")

        default:
            switch try scalar(.string(name), kind, path: path) {
            case .int32(let value): return .int32(value)
            case .int64(let value): return .int64(value)
            case .uint32(let value): return .uint32(value)
            case .uint64(let value): return .uint64(value)
            default: throw Google.ProtocolBuffers.JSON.Error(.format, at: path)
            }
        }
    }

    private func element(
        _ json: IETF.RFC.`8259`.Value,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) -> Google.ProtocolBuffers.Message.Value? {
        switch kind {
        case .message(let name, _):
            if json == .null, name != Google.ProtocolBuffers.JSON.Special.valueName { throw Google.ProtocolBuffers.JSON.Error(.null, at: path) }
            return .message(try message(json, named: name, path: path, depth: depth + 1))

        case .enum(let type):
            return try enumeration(json, type, path: path)

        default:
            if json == .null { throw Google.ProtocolBuffers.JSON.Error(.null, at: path) }
            return try scalar(json, kind, path: path)
        }
    }

    private func enumeration(
        _ json: IETF.RFC.`8259`.Value,
        _ type: Google.ProtocolBuffers.Schema.Enum,
        path: [Google.ProtocolBuffers.JSON.Error.Step]
    ) throws(Google.ProtocolBuffers.JSON.Error) -> Google.ProtocolBuffers.Message.Value? {
        switch json {
        case .null:
            guard type.name == Google.ProtocolBuffers.JSON.Special.nullValue else { throw Google.ProtocolBuffers.JSON.Error(.null, at: path) }
            return .enum(0)

        case .string(let name):
            if let value = type.values.first(where: { $0.name == name }) { return .enum(value.number) }
            guard options.unknown == .skip else { throw Google.ProtocolBuffers.JSON.Error(.name(name), at: path) }
            return nil

        case .number(let number):
            let value: Int32 = try integer(number.original.string, path: path)
            if type.holds(value) { return .enum(value) }
            guard options.unknown == .skip else { throw Google.ProtocolBuffers.JSON.Error(.range, at: path) }
            return nil

        default:
            throw Google.ProtocolBuffers.JSON.Error(.expected(.string), at: path)
        }
    }

    func integer<Value: FixedWidthInteger>(_ text: String, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) -> Value {
        do throws(Google.ProtocolBuffers.JSON.Error.Reason) {
            return try Google.ProtocolBuffers.JSON.Integer(text).value()
        } catch {
            throw Google.ProtocolBuffers.JSON.Error(error, at: path)
        }
    }
}
