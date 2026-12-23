public import Google

extension Double: Google.ProtocolBuffers.Wrappable {

    public static var wrapperName: String { "google.protobuf.DoubleValue" }

    public static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .double }

    public init?(wrapped value: Google.ProtocolBuffers.Message.Value) {
        guard case .double(let value) = value else { return nil }
        self = value
    }

    public var wrapped: Google.ProtocolBuffers.Message.Value { .double(self) }
}
