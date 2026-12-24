internal import Google_Protocol_Buffers
internal import IETF_RFC_8259

extension Google.ProtocolBuffers.JSON.Writer {

    func write(
        _ special: Google.ProtocolBuffers.JSON.Special,
        _ message: Google.ProtocolBuffers.Message,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Value {
        switch special {
        case .any:
            return try any(message, path: path, depth: depth)

        case .timestamp:
            guard
                let time = Google.ProtocolBuffers.Timestamp(seconds: int64(message), nanoseconds: nanoseconds(message)),
                let text = Google.ProtocolBuffers.JSON.Temporal.text(time)
            else { throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path) }
            return .string(text)

        case .duration:
            guard let duration = Google.ProtocolBuffers.Duration(seconds: int64(message), nanoseconds: nanoseconds(message)) else {
                throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path)
            }
            return .string(Google.ProtocolBuffers.JSON.Temporal.text(duration))

        case .fieldMask:
            var names: [String] = []
            if case .repeated(let values) = message[1] {
                for case .string(let declared) in values {
                    let segments = declared.split(separator: ".", omittingEmptySubsequences: false).map { segment in
                        let name = String(segment)
                        let camel = Google.ProtocolBuffers.Schema.Field.jsonName(for: name)
                        return Google.ProtocolBuffers.JSON.Name.snake(camel) == name ? camel : ""
                    }
                    guard !segments.contains(""), !declared.utf8.contains(UInt8(ascii: ",")) else {
                        throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path)
                    }
                    names.append(segments.joined(separator: "."))
                }
            }
            return .string(names.joined(separator: ","))

        case .structure:
            var members: Members = []
            if case .map(let entries) = message[1] {
                for (key, value) in entries.sorted(by: { $0.key < $1.key }) {
                    guard case .string(let name) = key, let held = value.message else { continue }
                    members.append((key: name, value: try self.message(held, path: path + [.key(name)], depth: depth + 1)))
                }
            }
            return Self.object(members)

        case .list:
            var items: [IETF.RFC.`8259`.Value] = []
            if case .repeated(let values) = message[1] {
                for (index, value) in values.enumerated() {
                    guard let held = value.message else { continue }
                    items.append(try self.message(held, path: path + [.index(index)], depth: depth + 1))
                }
            }
            return .array(IETF.RFC.`8259`.Array(items))

        case .value:
            return try dynamic(message, path: path, depth: depth)

        case .wrapper(let kind):
            guard case .singular(let value) = message[1] else { throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path) }
            return try element(value, kind, path: path, depth: depth)
        }
    }

    private func int64(_ message: Google.ProtocolBuffers.Message) -> Int64 {
        guard case .singular(.int64(let value)) = message[1] else { return 0 }
        return value
    }

    private func nanoseconds(_ message: Google.ProtocolBuffers.Message) -> Int32 {
        guard case .singular(.int32(let value)) = message[2] else { return 0 }
        return value
    }

    private func dynamic(_ message: Google.ProtocolBuffers.Message, path: [Google.ProtocolBuffers.JSON.Error.Step], depth: UInt32) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Value {
        for number: Google.ProtocolBuffers.FieldNumber in [1, 2, 3, 4, 5, 6] where message.has(number) {
            guard case .singular(let value) = message[number] else { break }
            switch value {
            case .enum: return .null

            case .double(let value):
                guard value.isFinite else { throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path) }
                return Self.floating(value, String(value))

            case .string(let value): return .string(value)

            case .bool(let value): return .bool(value)

            case .message(let held): return try self.message(held, path: path, depth: depth + 1)

            default: break
            }
        }
        throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path)
    }

    private func any(_ message: Google.ProtocolBuffers.Message, path: [Google.ProtocolBuffers.JSON.Error.Step], depth: UInt32) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Value {
        var url = ""
        var bytes: [Byte] = []
        if case .singular(.string(let value)) = message[1] { url = value }
        if case .singular(.bytes(let value)) = message[2] { bytes = value }
        if url.isEmpty, bytes.isEmpty { return Self.object([]) }
        let packed = Google.ProtocolBuffers.`Any`(resourceName: url, value: bytes)
        guard let name = packed.typeName else { throw Google.ProtocolBuffers.JSON.Error(.type(name: url), at: path) }
        let holder = schema.messages[name] == nil ? Google.ProtocolBuffers.Schema.wellKnown : schema
        guard holder.messages[name] != nil else { throw Google.ProtocolBuffers.JSON.Error(.type(name: name), at: path) }
        let held: Google.ProtocolBuffers.Message
        do throws(Google.ProtocolBuffers.Error) {
            held = try Google.ProtocolBuffers.Message(decoding: bytes, as: name, in: holder, limits: options.limits)
        } catch {
            throw Google.ProtocolBuffers.JSON.Error(.wire(error), at: path)
        }
        try check(depth: depth + 1, path: path)
        var result: Members = [(key: "@type", value: .string(url))]
        if let special = Google.ProtocolBuffers.JSON.Special(name) {
            result.append((key: "value", value: try write(special, held, path: path + [.field("value")], depth: depth + 1)))
        } else {
            result += try members(held, path: path, depth: depth + 1)
        }
        return Self.object(result)
    }
}
