public import Google

extension Google.ProtocolBuffers {

    public struct Features: Sendable, Hashable {

        public var fieldPresence: FieldPresence = .explicit

        public var enumType: EnumType = .closed

        public var repeatedFieldEncoding: RepeatedFieldEncoding = .expanded

        public var utf8Validation: Utf8Validation = .none

        public var messageEncoding: MessageEncoding = .lengthPrefixed

        public var jsonFormat: JsonFormat = .legacyBestEffort

        public var enforceNamingStyle: EnforceNamingStyle = .styleLegacy

        public var defaultSymbolVisibility: DefaultSymbolVisibility = .exportAll

        public var enforceProtoLimits: EnforceProtoLimits = .legacyNoExplicitLimits
    }
}

extension Google.ProtocolBuffers.Features {

    public init(edition: Google.ProtocolBuffers.Edition) {
        self.init()
        guard edition >= .proto3 else { return }
        fieldPresence = edition == .proto3 ? .implicit : .explicit
        enumType = .open
        repeatedFieldEncoding = .packed
        utf8Validation = .verify
        jsonFormat = .allow
        guard edition >= .edition2024 else { return }
        enforceNamingStyle = .style2024
        defaultSymbolVisibility = .exportTopLevel
        guard edition >= .edition2026 else { return }
        enforceNamingStyle = .style2026
        defaultSymbolVisibility = .strict
        enforceProtoLimits = .protoLimits2026
    }

    public mutating func override(with set: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Schema.Error) {
        guard set.type.name == "google.protobuf.FeatureSet" else { throw .unresolved(name: set.type.name) }
        if let record = set.unknown.first(where: { $0.number < 1000 }) { throw .feature(number: record.number) }
        if let value: FieldPresence = set.choice(1) { fieldPresence = value }
        if let value: EnumType = set.choice(2) { enumType = value }
        if let value: RepeatedFieldEncoding = set.choice(3) { repeatedFieldEncoding = value }
        if let value: Utf8Validation = set.choice(4) { utf8Validation = value }
        if let value: MessageEncoding = set.choice(5) { messageEncoding = value }
        if let value: JsonFormat = set.choice(6) { jsonFormat = value }
        if let value: EnforceNamingStyle = set.choice(7) { enforceNamingStyle = value }
        if let value: DefaultSymbolVisibility = set.choice(8) { defaultSymbolVisibility = value }
        if let value: EnforceProtoLimits = set.choice(9) { enforceProtoLimits = value }
    }
}
