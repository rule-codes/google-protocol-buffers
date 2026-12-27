public import Google

extension Google.ProtocolBuffers {

    public struct Schema: Sendable, Hashable {

        public let messages: [String: Message]

        public let enums: [String: Enum]

        init(trusted messages: [Message], enums: [Enum] = []) {
            self.messages = Dictionary(uniqueKeysWithValues: messages.map { ($0.name, $0) })
            self.enums = Dictionary(uniqueKeysWithValues: enums.map { ($0.name, $0) })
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
        var extended = Dictionary(uniqueKeysWithValues: messages.map { ($0.name, $0) })
        for `extension` in extensions {
            guard extended[`extension`.extendee] != nil else { throw .unresolved(name: `extension`.extendee) }
            extended[`extension`.extendee]?.extensions.append(`extension`.field)
        }
        for message in extended.values {
            try message.check(in: extended)
        }
        self.init(
            trusted: extended.values.map {
                Message(
                    name: $0.name,
                    fields: $0.fields,
                    extensionRanges: $0.extensionRanges,
                    extensions: $0.extensions,
                    reservedNames: $0.reservedNames
                )
            },
            enums: enums
        )
    }
}
