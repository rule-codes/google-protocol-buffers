public import Google

extension Google.ProtocolBuffers {

    public struct Schema: Sendable, Hashable {

        public let messages: [String: Message]

        public let enums: [String: Enum]

        init(trusted messages: [Message], enums: [Enum] = []) {
            self.init(messages: Self.named(messages), enums: Self.named(enums))
        }

        private init(messages: [String: Message], enums: [String: Enum]) {
            self.messages = messages
            self.enums = enums
        }
    }
}

extension Google.ProtocolBuffers.Schema {

    public init(
        messages: [Message],
        enums: [Enum] = [],
        extensions: [Extension] = []
    ) throws(Error) {
        var names: Set<String> = []
        for name in messages.map(\.name) + enums.map(\.name) {
            guard names.insert(name).inserted else { throw .duplicate(name: name) }
        }
        for `enum` in enums {
            try `enum`.check()
        }
        var extended = Self.named(messages)
        for `extension` in extensions {
            guard extended[`extension`.extendee] != nil else { throw .unresolved(name: `extension`.extendee) }
            extended[`extension`.extendee]?.extensions.append(`extension`.field)
        }
        for message in extended.values {
            try message.check(in: extended)
        }
        self.init(
            messages: extended.mapValues {
                Message(
                    name: $0.name,
                    fields: $0.fields,
                    extensionRanges: $0.extensionRanges,
                    extensions: $0.extensions,
                    reservedNames: $0.reservedNames
                )
            },
            enums: Self.named(enums)
        )
    }

    private static func named(_ messages: [Message]) -> [String: Message] {
        var named: [String: Message] = [:]
        for message in messages { named[message.name] = message }
        return named
    }

    private static func named(_ enums: [Enum]) -> [String: Enum] {
        var named: [String: Enum] = [:]
        for `enum` in enums { named[`enum`.name] = `enum` }
        return named
    }
}
