public import Google

extension Bool: Google.ProtocolBuffers.Wrappable {

    public static var wrapperName: String { "google.protobuf.BoolValue" }

    public static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .bool }

    public init?(wrapped value: Google.ProtocolBuffers.Message.Value) {
        guard case .bool(let value) = value else { return nil }
        self = value
    }

    public var wrapped: Google.ProtocolBuffers.Message.Value { .bool(self) }
}
