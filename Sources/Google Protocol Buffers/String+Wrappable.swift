public import Google

extension String: Google.ProtocolBuffers.Wrappable {

    public static var wrapperName: String { "google.protobuf.StringValue" }

    public static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .string }

    public init?(wrapped value: Google.ProtocolBuffers.Message.Value) {
        guard case .string(let value) = value else { return nil }
        self = value
    }

    public var wrapped: Google.ProtocolBuffers.Message.Value { .string(self) }
}
