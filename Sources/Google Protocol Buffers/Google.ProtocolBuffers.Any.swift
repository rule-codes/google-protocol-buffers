public import Byte
public import Google

extension Google.ProtocolBuffers {

    public struct `Any`: Sendable, Hashable {

        public var resourceName: String

        public var value: [Byte]

        public init(resourceName: String, value: [Byte]) {
            self.resourceName = resourceName
            self.value = value
        }
    }
}

extension Google.ProtocolBuffers.`Any` {

    public init(packing message: Google.ProtocolBuffers.Message, limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()) throws(Google.ProtocolBuffers.Error) {
        self.init(resourceName: "type.googleapis.com/\(message.type.name)", value: try message.bytes(limits: limits))
    }

    public var typeName: String? {
        guard let slash = resourceName.utf8.lastIndex(of: UInt8(ascii: "/")) else { return nil }
        return String(resourceName[resourceName.utf8.index(after: slash)...])
    }

    public func unpacked(
        in schema: Google.ProtocolBuffers.Schema,
        limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
    ) throws(Google.ProtocolBuffers.Error) -> Google.ProtocolBuffers.Message {
        guard let typeName else { throw .type(name: resourceName) }
        return try Google.ProtocolBuffers.Message(decoding: value, as: typeName, in: schema, limits: limits)
    }
}

extension Google.ProtocolBuffers.`Any`: Google.ProtocolBuffers.WellKnown {

    public static let type = Google.ProtocolBuffers.Schema.Message(
        name: "google.protobuf.Any",
        fields: [
            Google.ProtocolBuffers.Schema.Field("type_url", 1, .string, .singular(.implicit)),
            Google.ProtocolBuffers.Schema.Field("value", 2, .bytes, .singular(.implicit)),
        ]
    )

    public init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        try message.check(Self.type)
        var value: [Byte] = []
        if case .bytes(let bytes) = message.singular(2) { value = bytes }
        self.init(resourceName: message.string(1) ?? "", value: value)
    }

    public var message: Google.ProtocolBuffers.Message {
        var message = Google.ProtocolBuffers.Message(type: Self.type)
        message.put(.string(resourceName), at: 1)
        message.put(.bytes(value), at: 2)
        return message
    }
}
