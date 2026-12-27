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
            guard let text = known(Google.ProtocolBuffers.Timestamp.self, message)?.jsonText else {
                throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path)
            }
            return .string(text)

        case .duration:
            guard let text = known(Google.ProtocolBuffers.Duration.self, message)?.jsonText else {
                throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path)
            }
            return .string(text)

        case .fieldMask:
            guard let text = known(Google.ProtocolBuffers.FieldMask.self, message)?.jsonText else {
                throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path)
            }
            return .string(text)

        case .structure:
            var members: Members = []
            if case .map(let entries) = message[1] {
                for case (.string(let name), .message(let held)) in entries.sorted(by: { $0.key < $1.key }) {
                    let inner = path + [.key(name)]
                    members.append((key: name, value: try self.message(held, path: inner, depth: try options.deeper(than: depth, path: inner))))
                }
            }
            return Self.object(members)

        case .list:
            var items: [IETF.RFC.`8259`.Value] = []
            if case .repeated(let values) = message[1] {
                for case (let index, .message(let held)) in values.enumerated() {
                    let inner = path + [.index(index)]
                    items.append(try self.message(held, path: inner, depth: try options.deeper(than: depth, path: inner)))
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

    private func known<Value: Google.ProtocolBuffers.WellKnown>(_: Value.Type, _ message: Google.ProtocolBuffers.Message) -> Value? {
        do throws(Google.ProtocolBuffers.Error) {
            return try Value(message)
        } catch {
            return nil
        }
    }

    private func dynamic(_ message: Google.ProtocolBuffers.Message, path: [Google.ProtocolBuffers.JSON.Error.Step], depth: UInt32) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Value {
        let numbers: [Google.ProtocolBuffers.FieldNumber] = [1, 2, 3, 4, 5, 6]
        switch numbers.first(where: message.has).flatMap({ message[$0] }) {
        case .singular(.enum): return .null
        case .singular(.double(let value)) where value.isFinite: return Self.floating(value, String(value))
        case .singular(.string(let value)): return .string(value)
        case .singular(.bool(let value)): return .bool(value)

        case .singular(.message(let held)):
            return try self.message(held, path: path, depth: try options.deeper(than: depth, path: path))

        default: throw Google.ProtocolBuffers.JSON.Error(.unrepresentable, at: path)
        }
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
        let deeper = try options.deeper(than: depth, path: path)
        var result: Members = [(key: "@type", value: .string(url))]
        if let special = Google.ProtocolBuffers.JSON.Special(name) {
            result.append((key: "value", value: try write(special, held, path: path + [.field("value")], depth: deeper)))
        } else {
            result += try members(held, path: path, depth: deeper)
        }
        return Self.object(result)
    }
}
