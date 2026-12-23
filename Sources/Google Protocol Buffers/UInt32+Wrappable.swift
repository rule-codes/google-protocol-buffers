public import Google

extension UInt32: Google.ProtocolBuffers.Wrappable {

    public static var wrapperName: String { "google.protobuf.UInt32Value" }

    public static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .uint32 }

    public init?(wrapped value: Google.ProtocolBuffers.Message.Value) {
        guard case .uint32(let value) = value else { return nil }
        self = value
    }

    public var wrapped: Google.ProtocolBuffers.Message.Value { .uint32(self) }
}
