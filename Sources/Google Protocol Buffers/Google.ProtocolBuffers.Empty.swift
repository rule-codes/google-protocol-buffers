public import Google

extension Google.ProtocolBuffers {

    public struct Empty: Sendable, Hashable {

        public init() {}
    }
}

extension Google.ProtocolBuffers.Empty: Google.ProtocolBuffers.WellKnown {

    public static let type = Google.ProtocolBuffers.Schema.Message(name: "google.protobuf.Empty", fields: [])

    public init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        try message.check(Self.type)
        self.init()
    }

    public var message: Google.ProtocolBuffers.Message { Google.ProtocolBuffers.Message(type: Self.type) }
}
