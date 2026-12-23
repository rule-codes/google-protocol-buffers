public import Google

extension Float: Google.ProtocolBuffers.Wrappable {

    public static var wrapperName: String { "google.protobuf.FloatValue" }

    public static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .float }

    public init?(wrapped value: Google.ProtocolBuffers.Message.Value) {
        guard case .float(let value) = value else { return nil }
        self = value
    }

    public var wrapped: Google.ProtocolBuffers.Message.Value { .float(self) }
}
