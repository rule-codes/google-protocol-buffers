public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.JSON {

    public struct Error: Swift.Error, Hashable {

        public var reason: Reason

        public var path: [Step]

        public init(_ reason: Reason, at path: [Step] = []) {
            self.reason = reason
            self.path = path
        }
    }
}
