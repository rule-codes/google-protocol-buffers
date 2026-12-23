public import Google

extension UInt64: Google.ProtocolBuffers.Wrappable {

    public static var wrapperName: String { "google.protobuf.UInt64Value" }

    public static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .uint64 }

    public init?(wrapped value: Google.ProtocolBuffers.Message.Value) {
        guard case .uint64(let value) = value else { return nil }
        self = value
    }

    public var wrapped: Google.ProtocolBuffers.Message.Value { .uint64(self) }
}
