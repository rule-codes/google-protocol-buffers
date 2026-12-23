public import Google

extension Google.ProtocolBuffers {

    public struct Struct: Sendable, Hashable {

        public var fields: [String: Google.ProtocolBuffers.Value]

        public init(_ fields: [String: Google.ProtocolBuffers.Value] = [:]) {
            self.fields = fields
        }
    }
}

extension Google.ProtocolBuffers.Struct: Google.ProtocolBuffers.WellKnown {

    public static let type = Google.ProtocolBuffers.Schema.Message(
        name: "google.protobuf.Struct",
        fields: [
            Google.ProtocolBuffers.Schema.Field("fields", 1, .message("google.protobuf.Value"), .map(key: .string))
        ]
    )

    public init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        try message.check(Self.type)
        self.init()
        guard case .map(let entries) = message.contents[1] else { return }
        for (key, value) in entries {
            guard case .string(let name) = key, let value = value.message else { continue }
            fields[name] = try Google.ProtocolBuffers.Value(value)
        }
    }

    public var message: Google.ProtocolBuffers.Message {
        var message = Google.ProtocolBuffers.Message(type: Self.type)
        var entries: [Google.ProtocolBuffers.Message.MapKey: Google.ProtocolBuffers.Message.Value] = [:]
        for (name, value) in fields {
            entries[.string(name)] = .message(value.message)
        }
        message.put(.map(entries), at: 1)
        return message
    }
}

extension Google.ProtocolBuffers.Struct: ExpressibleByDictionaryLiteral {

    public init(dictionaryLiteral elements: (String, Google.ProtocolBuffers.Value)...) {
        self.init(Dictionary(elements) { $1 })
    }
}
