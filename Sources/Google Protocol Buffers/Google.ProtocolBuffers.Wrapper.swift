public import Google

extension Google.ProtocolBuffers {

    public struct Wrapper<Wrapped: Google.ProtocolBuffers.Wrappable>: Sendable, Hashable {

        public var value: Wrapped

        public init(_ value: Wrapped) {
            self.value = value
        }
    }
}

extension Google.ProtocolBuffers.Wrapper: Google.ProtocolBuffers.WellKnown {

    public static var type: Google.ProtocolBuffers.Schema.Message {
        Google.ProtocolBuffers.Schema.Message(
            name: Wrapped.wrapperName,
            fields: [Google.ProtocolBuffers.Schema.Field("value", 1, Wrapped.wrappedKind, .singular(.implicit))]
        )
    }

    public init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        try message.check(Self.type)
        guard
            case .singular(let held) = message[1],
            let value = Wrapped(wrapped: held)
        else { throw .value(type: Self.type.name) }
        self.init(value)
    }

    public var message: Google.ProtocolBuffers.Message {
        var message = Google.ProtocolBuffers.Message(type: Self.type)
        message.put(value.wrapped, at: 1)
        return message
    }
}
