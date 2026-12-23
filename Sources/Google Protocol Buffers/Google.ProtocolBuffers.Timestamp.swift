public import Google

extension Google.ProtocolBuffers {

    public struct Timestamp: Sendable, Hashable {

        public let seconds: Int64

        public let nanoseconds: Int32

        public init?(seconds: Int64, nanoseconds: Int32 = 0) {
            guard
                -62_135_596_800...253_402_300_799 ~= seconds,
                0...999_999_999 ~= nanoseconds
            else { return nil }
            self.seconds = seconds
            self.nanoseconds = nanoseconds
        }
    }
}

extension Google.ProtocolBuffers.Timestamp: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.seconds, lhs.nanoseconds) < (rhs.seconds, rhs.nanoseconds)
    }
}

extension Google.ProtocolBuffers.Timestamp: Google.ProtocolBuffers.WellKnown {

    public static let type = Google.ProtocolBuffers.Schema.Message(
        name: "google.protobuf.Timestamp",
        fields: [
            Google.ProtocolBuffers.Schema.Field("seconds", 1, .int64, .singular(.implicit)),
            Google.ProtocolBuffers.Schema.Field("nanos", 2, .int32, .singular(.implicit)),
        ]
    )

    public init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        try message.check(Self.type)
        guard let value = Self(seconds: message.int64(1) ?? 0, nanoseconds: message.int32(2) ?? 0) else {
            throw .value(type: Self.type.name)
        }
        self = value
    }

    public var message: Google.ProtocolBuffers.Message {
        var message = Google.ProtocolBuffers.Message(type: Self.type)
        message.put(.int64(seconds), at: 1)
        message.put(.int32(nanoseconds), at: 2)
        return message
    }
}
