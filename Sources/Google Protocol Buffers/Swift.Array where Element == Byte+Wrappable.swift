public import Byte
public import Google

extension Swift.Array: Google.ProtocolBuffers.Wrappable where Element == Byte {

    public static var wrapperName: String { "google.protobuf.BytesValue" }

    public static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { .bytes }

    public init?(wrapped value: Google.ProtocolBuffers.Message.Value) {
        guard case .bytes(let value) = value else { return nil }
        self = value
    }

    public var wrapped: Google.ProtocolBuffers.Message.Value { .bytes(self) }
}
