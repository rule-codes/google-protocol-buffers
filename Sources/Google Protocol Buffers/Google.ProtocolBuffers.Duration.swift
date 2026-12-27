public import Google

extension Google.ProtocolBuffers {

    public struct Duration: Sendable, Hashable {

        public let seconds: Int64

        public let nanoseconds: Int32

        public init?(seconds: Int64, nanoseconds: Int32 = 0) {
            guard
                -315_576_000_000...315_576_000_000 ~= seconds,
                -999_999_999...999_999_999 ~= nanoseconds,
                seconds == 0 || nanoseconds == 0 || (seconds < 0) == (nanoseconds < 0)
            else { return nil }
            self.seconds = seconds
            self.nanoseconds = nanoseconds
        }
    }
}

extension Google.ProtocolBuffers.Duration {

    public init?(_ duration: Swift.Duration) {
        let (seconds, attoseconds) = duration.attoseconds.quotientAndRemainder(dividingBy: 1_000_000_000_000_000_000)
        guard let seconds = Int64(exactly: seconds) else { return nil }
        self.init(seconds: seconds, nanoseconds: Int32(truncatingIfNeeded: Int64(truncatingIfNeeded: attoseconds) / 1_000_000_000))
    }

    public var duration: Swift.Duration {
        .seconds(seconds) + .nanoseconds(nanoseconds)
    }
}

extension Google.ProtocolBuffers.Duration: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool {
        (lhs.seconds, lhs.nanoseconds) < (rhs.seconds, rhs.nanoseconds)
    }
}

extension Google.ProtocolBuffers.Duration: Google.ProtocolBuffers.WellKnown {

    public static let type = Google.ProtocolBuffers.Schema.Message(
        name: "google.protobuf.Duration",
        fields: [
            Google.ProtocolBuffers.Schema.Field("seconds", 1, .int64, .singular(.implicit)),
            Google.ProtocolBuffers.Schema.Field("nanos", 2, .int32, .singular(.implicit)),
        ]
    )

    public init(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) {
        try message.check(Self.type)
        guard let value = Self(seconds: message.int64(1) ?? 0, nanoseconds: message.number(2)) else {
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
