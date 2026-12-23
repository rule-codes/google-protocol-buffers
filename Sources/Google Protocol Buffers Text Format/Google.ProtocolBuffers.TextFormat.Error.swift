public import Google_Protocol_Buffers
public import Text

extension Google.ProtocolBuffers.TextFormat {

    public struct Error: Swift.Error, Hashable {

        public let reason: Reason

        public let location: Text.Location

        public init(_ reason: Reason, at location: Text.Location) {
            self.reason = reason
            self.location = location
        }
    }
}
