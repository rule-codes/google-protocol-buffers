public import Byte
public import Google

extension Google.ProtocolBuffers {

    public protocol WellKnown: Sendable, Hashable {

        static var type: Google.ProtocolBuffers.Schema.Message { get }

        init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error)

        var message: Google.ProtocolBuffers.Message { get }
    }
}

extension Google.ProtocolBuffers.WellKnown {

    public init(decoding bytes: [Byte], limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()) throws(Google.ProtocolBuffers.Error) {
        try self.init(Google.ProtocolBuffers.Message(decoding: bytes, as: Self.type.name, in: .wellKnown, limits: limits))
    }

    public func bytes(limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()) throws(Google.ProtocolBuffers.Error) -> [Byte] {
        try message.bytes(limits: limits)
    }
}
