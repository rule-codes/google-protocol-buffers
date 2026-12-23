public import Google

extension Google.ProtocolBuffers.Schema {

    struct Descriptors {

        var scopes: [Scope] = []

        var entries: [String: Scope] = [:]

        var named: [String: Enum] = [:]

        var enums: [Enum] = []

        var messages: [Message] = []

        var extensions: [(Google.ProtocolBuffers.Message, Google.ProtocolBuffers.Features)] = []

        var fields: [Extension] = []
    }
}

extension Google.ProtocolBuffers.Schema.Descriptors {

    static func path(_ name: String) -> String {
        name.hasPrefix(".") ? String(name.dropFirst()) : name
    }

    private static func join(_ prefix: String, _ name: String?) -> String {
        prefix.isEmpty ? name ?? "" : "\(prefix).\(name ?? "")"
    }

    mutating func collect(_ file: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Schema.Error) {
        var features = Google.ProtocolBuffers.Features(edition: try Self.edition(file))
        try Self.override(&features, file.message(8)?.message(50))
        let package = file.string(2) ?? ""
        for `enum` in file.messages(5) {
            try collect(enum: `enum`, features, in: package)
        }
        for message in file.messages(4) {
            try collect(message: message, features, in: package)
        }
        collect(extensions: file.messages(7), features, in: package)
    }

    mutating func read(_ scope: Scope) throws(Google.ProtocolBuffers.Schema.Error) {
        let oneofs = scope.descriptor.messages(8)
        var fields: [Google.ProtocolBuffers.Schema.Field] = []
        for descriptor in scope.descriptor.messages(2) {
            fields.append(try field(descriptor, scope.features, in: oneofs, prefix: nil))
        }
        var ranges: [ClosedRange<Google.ProtocolBuffers.FieldNumber>] = []
        for range in scope.descriptor.messages(5) {
            guard
                let lower = Self.number(range.int32(1) ?? 0),
                let upper = Self.number((range.int32(2) ?? 0) &- 1),
                lower <= upper
            else { throw .number(field: scope.name) }
            ranges.append(lower...upper)
        }
        var reserved: Set<String> = []
        if case .repeated(let names) = scope.descriptor.contents[10] {
            for case .string(let name) in names {
                reserved.insert(name)
            }
        }
        messages.append(
            Google.ProtocolBuffers.Schema.Message(name: scope.name, fields: fields, extensionRanges: ranges, reservedNames: reserved)
        )
    }

    func field(
        _ descriptor: Google.ProtocolBuffers.Message,
        _ inherited: Google.ProtocolBuffers.Features,
        in oneofs: [Google.ProtocolBuffers.Message],
        prefix: String?
    ) throws(Google.ProtocolBuffers.Schema.Error) -> Google.ProtocolBuffers.Schema.Field {
        let short = descriptor.string(1) ?? ""
        let name = prefix == nil ? short : Self.path(short)
        guard let number = Self.number(descriptor.int32(3) ?? 0) else { throw .number(field: name) }
        var features = inherited
        var oneof: String?
        if let index = descriptor.int32(9) {
            guard oneofs.indices.contains(Int(index)) else { throw .oneof(field: name) }
            let declared = oneofs[Int(index)]
            try Self.override(&features, declared.message(2)?.message(1))
            if descriptor.bool(17) != true { oneof = declared.string(1) }
        }
        try Self.override(&features, descriptor.message(8)?.message(21))
        let isRepeated = descriptor.choice(4) == Label.repeated
        if isRepeated, let entry = entries[Self.path(descriptor.string(6) ?? "")] {
            return try map(entry, name, number, descriptor.string(10))
        }
        let kind = try kind(descriptor, features, name)
        let cardinality: Google.ProtocolBuffers.Schema.Field.Cardinality
        if isRepeated {
            if let packed = descriptor.message(8)?.bool(2) {
                features.repeatedFieldEncoding = packed ? .packed : .expanded
            }
            cardinality = .repeated(kind.isPackable ? features.repeatedFieldEncoding : .expanded)
        } else {
            cardinality = .singular(presence(descriptor, features, kind))
        }
        return Google.ProtocolBuffers.Schema.Field(
            name,
            number,
            kind,
            cardinality,
            oneof: oneof,
            default: try descriptor.string(7).map { text throws(Google.ProtocolBuffers.Schema.Error) in
                guard let value = kind.value(text) else { throw .defaultValue(field: name) }
                return value
            },
            jsonName: prefix == nil ? descriptor.string(10) : nil
        )
    }
}

extension Google.ProtocolBuffers.Schema.Descriptors {

    private static func edition(_ file: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Schema.Error) -> Google.ProtocolBuffers.Edition {
        switch file.string(12) ?? "" {
        case "", "proto2": return .proto2

        case "proto3": return .proto3

        case "editions":
            if let edition: Google.ProtocolBuffers.Edition = file.choice(14) { return edition }

        default: break
        }
        throw .edition(file: file.string(1) ?? "")
    }

    private static func override(_ features: inout Google.ProtocolBuffers.Features, _ set: Google.ProtocolBuffers.Message?) throws(Google.ProtocolBuffers.Schema.Error) {
        if let set { try features.override(with: set) }
    }

    private static func number(_ value: Int32) -> Google.ProtocolBuffers.FieldNumber? {
        UInt32(exactly: value).flatMap { Google.ProtocolBuffers.FieldNumber(exactly: $0) }
    }

    private mutating func collect(
        enum descriptor: Google.ProtocolBuffers.Message,
        _ inherited: Google.ProtocolBuffers.Features,
        in prefix: String
    ) throws(Google.ProtocolBuffers.Schema.Error) {
        var features = inherited
        try Self.override(&features, descriptor.message(3)?.message(7))
        let `enum` = Google.ProtocolBuffers.Schema.Enum(
            name: Self.join(prefix, descriptor.string(1)),
            type: features.enumType,
            values: descriptor.messages(2).map { Google.ProtocolBuffers.Schema.Enum.Value($0.string(1) ?? "", $0.int32(2) ?? 0) }
        )
        enums.append(`enum`)
        named[`enum`.name] = `enum`
    }

    private mutating func collect(
        message descriptor: Google.ProtocolBuffers.Message,
        _ inherited: Google.ProtocolBuffers.Features,
        in prefix: String
    ) throws(Google.ProtocolBuffers.Schema.Error) {
        let name = Self.join(prefix, descriptor.string(1))
        let options = descriptor.message(7)
        if options?.bool(1) == true { throw .messageSet(name: name) }
        var features = inherited
        try Self.override(&features, options?.message(12))
        let scope = Scope(name: name, descriptor: descriptor, features: features)
        if options?.bool(7) == true {
            entries[name] = scope
            return
        }
        scopes.append(scope)
        for `enum` in descriptor.messages(4) {
            try collect(enum: `enum`, features, in: name)
        }
        for message in descriptor.messages(3) {
            try collect(message: message, features, in: name)
        }
        collect(extensions: descriptor.messages(6), features, in: name)
    }

    private mutating func collect(extensions descriptors: [Google.ProtocolBuffers.Message], _ features: Google.ProtocolBuffers.Features, in prefix: String) {
        for descriptor in descriptors {
            var descriptor = descriptor
            descriptor.put(.string(Self.join(prefix, descriptor.string(1))), at: 1)
            extensions.append((descriptor, features))
        }
    }

    private func map(
        _ entry: Scope,
        _ name: String,
        _ number: Google.ProtocolBuffers.FieldNumber,
        _ jsonName: String?
    ) throws(Google.ProtocolBuffers.Schema.Error) -> Google.ProtocolBuffers.Schema.Field {
        var kinds: [Google.ProtocolBuffers.FieldNumber: Google.ProtocolBuffers.Schema.Field.Kind] = [:]
        for descriptor in entry.descriptor.messages(2) {
            var features = entry.features
            try Self.override(&features, descriptor.message(8)?.message(21))
            features.messageEncoding = .lengthPrefixed
            if let number = Self.number(descriptor.int32(3) ?? 0) {
                kinds[number] = try kind(descriptor, features, name)
            }
        }
        guard let key = kinds[1] else { throw .mapKey(field: name) }
        guard let value = kinds[2] else { throw .mapValue(field: name) }
        return Google.ProtocolBuffers.Schema.Field(name, number, value, .map(key: key), jsonName: jsonName)
    }

    private func presence(
        _ descriptor: Google.ProtocolBuffers.Message,
        _ features: Google.ProtocolBuffers.Features,
        _ kind: Google.ProtocolBuffers.Schema.Field.Kind
    ) -> Google.ProtocolBuffers.Features.FieldPresence {
        if descriptor.choice(4) == Label.required { return .legacyRequired }
        if features.fieldPresence == .legacyRequired { return .legacyRequired }
        if descriptor.has(9) || descriptor.has(2) || kind.zero == nil { return .explicit }
        return features.fieldPresence
    }

    private func kind(
        _ descriptor: Google.ProtocolBuffers.Message,
        _ features: Google.ProtocolBuffers.Features,
        _ name: String
    ) throws(Google.ProtocolBuffers.Schema.Error) -> Google.ProtocolBuffers.Schema.Field.Kind {
        let type = Self.path(descriptor.string(6) ?? "")
        switch descriptor.singular(5) {
        case .enum(1): return .double
        case .enum(2): return .float
        case .enum(3): return .int64
        case .enum(4): return .uint64
        case .enum(5): return .int32
        case .enum(6): return .fixed64
        case .enum(7): return .fixed32
        case .enum(8): return .bool
        case .enum(9): return .string(features.utf8Validation)
        case .enum(10): return .message(type, .delimited)
        case .enum(11): return .message(type, features.messageEncoding)
        case .enum(12): return .bytes
        case .enum(13): return .uint32
        case .enum(15): return .sfixed32
        case .enum(16): return .sfixed64
        case .enum(17): return .sint32
        case .enum(18): return .sint64

        case .enum(14):
            guard let `enum` = named[type] else { throw .unresolved(name: type) }
            return .enum(`enum`)

        default:
            if let `enum` = named[type] { return .enum(`enum`) }
            guard !type.isEmpty else { throw .unresolved(name: name) }
            return .message(type, features.messageEncoding)
        }
    }
}
