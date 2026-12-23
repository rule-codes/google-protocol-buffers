public import Google

extension Google.ProtocolBuffers.Schema {

    public struct Message: Sendable, Hashable {

        public let name: String

        public let fields: [Field]

        public let extensionRanges: [ClosedRange<Google.ProtocolBuffers.FieldNumber>]

        public let reservedNames: Set<String>

        public internal(set) var extensions: [Field]

        let table: [Google.ProtocolBuffers.FieldNumber: Field]

        let names: [String: Google.ProtocolBuffers.FieldNumber]

        let required: [Field]

        init(
            name: String,
            fields: [Field],
            extensionRanges: [ClosedRange<Google.ProtocolBuffers.FieldNumber>],
            extensions: [Field],
            reservedNames: Set<String>
        ) {
            self.name = name
            self.fields = fields
            self.extensionRanges = extensionRanges
            self.extensions = extensions
            self.reservedNames = reservedNames
            self.table = Dictionary((fields + extensions).map { ($0.number, $0) }) { first, _ in first }
            self.names = Dictionary(fields.map { ($0.name, $0.number) }) { first, _ in first }
            self.required = fields.filter { $0.cardinality == .singular(.legacyRequired) }
        }
    }
}

extension Google.ProtocolBuffers.Schema.Message {

    public init(
        name: String,
        fields: [Google.ProtocolBuffers.Schema.Field],
        extensionRanges: [ClosedRange<Google.ProtocolBuffers.FieldNumber>] = [],
        reservedNames: Set<String> = []
    ) {
        self.init(name: name, fields: fields, extensionRanges: extensionRanges, extensions: [], reservedNames: reservedNames)
    }

    public func field(_ number: Google.ProtocolBuffers.FieldNumber) -> Google.ProtocolBuffers.Schema.Field? {
        table[number]
    }

    public func field(_ name: String) -> Google.ProtocolBuffers.Schema.Field? {
        names[name].flatMap { table[$0] }
    }

    public func oneof(_ name: String) -> [Google.ProtocolBuffers.Schema.Field] {
        fields.filter { $0.oneof == name }
    }

    public func isExtensible(at number: Google.ProtocolBuffers.FieldNumber) -> Bool {
        extensionRanges.contains { $0.contains(number) }
    }

    func check(in messages: [String: Self]) throws(Google.ProtocolBuffers.Schema.Error) {
        var numbers: Set<Google.ProtocolBuffers.FieldNumber> = []
        var names: Set<String> = []
        for field in fields {
            guard names.insert(field.name).inserted else { throw .duplicate(name: "\(name).\(field.name)") }
            guard !isExtensible(at: field.number) else {
                throw .number(field: field.name)
            }
        }
        names = []
        for field in extensions {
            guard names.insert(field.name).inserted else { throw .duplicate(name: field.name) }
            guard field.oneof == nil else { throw .oneof(field: field.name) }
            guard isExtensible(at: field.number) else {
                throw .number(field: field.name)
            }
        }
        for field in fields + extensions {
            guard numbers.insert(field.number).inserted else { throw .number(field: field.name) }
            try field.check()
            if case .message(let type, _) = field.kind, messages[type] == nil {
                throw .unresolved(name: type)
            }
        }
    }
}
