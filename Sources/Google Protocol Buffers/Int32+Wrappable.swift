public import Google

extension Int32: Google.ProtocolBuffers.Wrappable {

    public static var wrapperName: String { "google.protobuf.Int32Value" }

    public static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .int32 }

    public init?(wrapped value: Google.ProtocolBuffers.Message.Value) {
        guard case .int32(let value) = value else { return nil }
        self = value
    }

    public var wrapped: Google.ProtocolBuffers.Message.Value { .int32(self) }
}
