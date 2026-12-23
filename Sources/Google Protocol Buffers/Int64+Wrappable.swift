public import Google

extension Int64: Google.ProtocolBuffers.Wrappable {

    public static var wrapperName: String { "google.protobuf.Int64Value" }

    public static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .int64 }

    public init?(wrapped value: Google.ProtocolBuffers.Message.Value) {
        guard case .int64(let value) = value else { return nil }
        self = value
    }

    public var wrapped: Google.ProtocolBuffers.Message.Value { .int64(self) }
}
