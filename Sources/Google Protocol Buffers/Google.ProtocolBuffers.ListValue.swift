public import Google

extension Google.ProtocolBuffers {

    public struct ListValue: Sendable, Hashable {

        public var values: [Google.ProtocolBuffers.Value]

        public init(_ values: [Google.ProtocolBuffers.Value] = []) {
            self.values = values
        }
    }
}

extension Google.ProtocolBuffers.ListValue: Google.ProtocolBuffers.WellKnown {

    public static let type = Google.ProtocolBuffers.Schema.Message(
        name: "google.protobuf.ListValue",
        fields: [
            Google.ProtocolBuffers.Schema.Field("values", 1, .message("google.protobuf.Value"), .repeated(.expanded))
        ]
    )

    public init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        try message.check(Self.type)
        self.init(try message.messages(1).map { value throws(Google.ProtocolBuffers.Error) in try Google.ProtocolBuffers.Value(value) })
    }

    public var message: Google.ProtocolBuffers.Message {
        var message = Google.ProtocolBuffers.Message(type: Self.type)
        message.put(.repeated(values.map { .message($0.message) }), at: 1)
        return message
    }
}

extension Google.ProtocolBuffers.ListValue: ExpressibleByArrayLiteral {

    public init(arrayLiteral elements: Google.ProtocolBuffers.Value...) {
        self.init(elements)
    }
}
