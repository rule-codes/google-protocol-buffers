internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Reader {

    mutating func pair(
        _ field: Google.ProtocolBuffers.Schema.Field,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind,
        into entries: inout [Google.ProtocolBuffers.Message.MapKey: Google.ProtocolBuffers.Message.Value]
    ) throws(Google.ProtocolBuffers.TextFormat.Error) {
        let (key, value) = try nested { reader, close throws(Google.ProtocolBuffers.TextFormat.Error) in
            var key: Google.ProtocolBuffers.Message.Value?
            var value: Google.ProtocolBuffers.Message.Value?
            while try !reader.isClosed(by: close) {
                let name = try reader.scanner.identifier()
                let isColon = reader.scanner.take(":")
                switch name {
                case "key" where key == nil:
                    guard isColon else { throw reader.scanner.error(.syntax(expected: "':'")) }
                    key = try reader.value(kind, field: field.name)

                case "value" where value == nil:
                    if case .message = field.kind {
                    } else if !isColon {
                        throw reader.scanner.error(.syntax(expected: "':'"))
                    }
                    value = try reader.value(field.kind, field: field.name)

                case "key", "value":
                    throw reader.scanner.error(.duplicate(field: name))

                default:
                    throw reader.scanner.error(.field(name: name))
                }
                reader.separator()
            }
            return (key, value)
        }
        guard let key = (key ?? kind.zero).flatMap(Google.ProtocolBuffers.Message.MapKey.init) else {
            throw scanner.error(.value(field: field.name))
        }
        if let value = value ?? field.kind.zero {
            entries[key] = value
        } else if case .message(let name, _) = field.kind {
            entries[key] = .message(try empty(name))
        }
    }
}
