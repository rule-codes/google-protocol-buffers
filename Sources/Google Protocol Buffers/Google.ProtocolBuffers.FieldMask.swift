public import Google

extension Google.ProtocolBuffers {

    public struct FieldMask: Sendable, Hashable {

        public var paths: [String]

        public init(_ paths: [String] = []) {
            self.paths = paths
        }
    }
}

extension Google.ProtocolBuffers.FieldMask: Google.ProtocolBuffers.WellKnown {

    public static let type = Google.ProtocolBuffers.Schema.Message(
        name: "google.protobuf.FieldMask",
        fields: [
            Google.ProtocolBuffers.Schema.Field("paths", 1, .string, .repeated(.expanded))
        ]
    )

    public init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        try message.check(Self.type)
        self.init()
        guard case .repeated(let values) = message.contents[1] else { return }
        for case .string(let path) in values {
            paths.append(path)
        }
    }

    public var message: Google.ProtocolBuffers.Message {
        var message = Google.ProtocolBuffers.Message(type: Self.type)
        message.put(.repeated(paths.map { .string($0) }), at: 1)
        return message
    }
}
