public import Google

extension Google.ProtocolBuffers.Schema {

    public struct Field: Sendable, Hashable {

        public let name: String

        public let number: Google.ProtocolBuffers.FieldNumber

        public let kind: Kind

        public let cardinality: Cardinality

        public let oneof: String?

        public let defaultValue: Google.ProtocolBuffers.Message.Value?

        public init(
            _ name: String,
            _ number: Google.ProtocolBuffers.FieldNumber,
            _ kind: Kind,
            _ cardinality: Cardinality = .singular(.explicit),
            oneof: String? = nil,
            default defaultValue: Google.ProtocolBuffers.Message.Value? = nil
        ) {
            self.name = name
            self.number = number
            self.kind = kind
            self.cardinality = cardinality
            self.oneof = oneof
            self.defaultValue = defaultValue
        }
    }
}

extension Google.ProtocolBuffers.Schema.Field {

    var initial: Google.ProtocolBuffers.Message.Content? {
        switch cardinality {
        case .singular: (defaultValue ?? kind.zero).map { .singular($0) }
        case .repeated: .repeated([])
        case .map: .map([:])
        }
    }

    func accepts(_ content: Google.ProtocolBuffers.Message.Content) -> Bool {
        switch (cardinality, content) {
        case (.singular, .singular(let value)):
            kind.accepts(value)

        case (.repeated, .repeated(let values)):
            values.allSatisfy(kind.accepts)

        case (.map(let key), .map(let entries)):
            entries.allSatisfy { key.accepts($0.key.value) && kind.accepts($0.value) }

        default:
            false
        }
    }

    func check() throws(Google.ProtocolBuffers.Schema.Error) {
        guard !Google.ProtocolBuffers.FieldNumber.reserved.contains(number) else { throw .number(field: name) }
        if oneof != nil, cardinality != .singular(.explicit) { throw .oneof(field: name) }
        if case .map(let key) = cardinality {
            guard key.isMapKey else { throw .mapKey(field: name) }
            if case .message(_, .delimited) = kind { throw .mapValue(field: name) }
        }
        if let defaultValue {
            guard case .singular = cardinality, kind.zero != nil, kind.accepts(defaultValue) else {
                throw .defaultValue(field: name)
            }
        }
    }
}
