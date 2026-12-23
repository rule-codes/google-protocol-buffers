public import Google

extension Google.ProtocolBuffers {

    public protocol Wrappable: Sendable, Hashable {

        static var wrapperName: String { get }

        static var wrappedKind: Google.ProtocolBuffers.Schema.Field.Kind { get }

        init?(wrapped value: Google.ProtocolBuffers.Message.Value)

        var wrapped: Google.ProtocolBuffers.Message.Value { get }
    }
}
