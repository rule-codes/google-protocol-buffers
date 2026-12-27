public import Google

extension Google.ProtocolBuffers {

    public struct Message: Sendable, Hashable {

        public let type: Google.ProtocolBuffers.Schema.Message

        public var unknown: [Google.ProtocolBuffers.Record]

        public internal(set) var contents: [Google.ProtocolBuffers.FieldNumber: Content]

        init(type: Google.ProtocolBuffers.Schema.Message) {
            self.type = type
            self.unknown = []
            self.contents = [:]
        }
    }
}

extension Google.ProtocolBuffers.Message {

    public init(_ name: String, in schema: Google.ProtocolBuffers.Schema) throws(Google.ProtocolBuffers.Error) {
        guard let type = schema.messages[name] else { throw .type(name: name) }
        self.init(type: type)
    }

    public subscript(number: Google.ProtocolBuffers.FieldNumber) -> Content? {
        contents[number] ?? type.field(number)?.initial
    }

    public subscript(name: String) -> Content? {
        type.field(name).flatMap { self[$0.number] }
    }

    public func has(_ number: Google.ProtocolBuffers.FieldNumber) -> Bool {
        contents[number] != nil
    }

    public func has(_ name: String) -> Bool {
        type.field(name).map { has($0.number) } ?? false
    }

    public func member(of oneof: String) -> Google.ProtocolBuffers.Schema.Field? {
        type.oneof(oneof).first { has($0.number) }
    }

    public mutating func set(_ content: Content, at number: Google.ProtocolBuffers.FieldNumber) throws(Error) {
        guard let field = type.field(number) else { throw .number(number) }
        guard field.accepts(content) else { throw .mismatch(field: field.name) }
        store(content, at: field)
    }

    public mutating func set(_ content: Content, at name: String) throws(Error) {
        guard let field = type.field(name) else { throw .name(name) }
        try set(content, at: field.number)
    }

    public mutating func set(_ value: Value, at number: Google.ProtocolBuffers.FieldNumber) throws(Error) {
        try set(.singular(value), at: number)
    }

    public mutating func set(_ value: Value, at name: String) throws(Error) {
        try set(.singular(value), at: name)
    }

    public mutating func remove(_ number: Google.ProtocolBuffers.FieldNumber) {
        contents[number] = nil
    }

    public mutating func remove(_ name: String) {
        if let field = type.field(name) { remove(field.number) }
    }

    public var missing: [String] {
        var missing: [String] = []
        for field in type.required where !has(field.number) {
            missing.append(field.name)
        }
        for (number, content) in contents.sorted(by: { $0.key < $1.key }) {
            if let name = type.field(number)?.name {
                for message in content.messages {
                    missing.append(contentsOf: message.missing.lazy.map { "\(name).\($0)" })
                }
            }
        }
        return missing
    }

    mutating func store(_ content: Content, at field: Google.ProtocolBuffers.Schema.Field) {
        if let oneof = field.oneof {
            for member in type.oneof(oneof) where member.number != field.number {
                contents[member.number] = nil
            }
        }
        let isAbsent =
            switch content {
            case .singular(let value): field.cardinality == .singular(.implicit) && value == field.kind.zero
            case .repeated(let values): values.isEmpty
            case .map(let entries): entries.isEmpty
            }
        contents[field.number] = isAbsent ? nil : content
    }
}
