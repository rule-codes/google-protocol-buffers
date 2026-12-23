public import Google

extension Google.ProtocolBuffers.Schema.Enum {

    public struct Value: Sendable, Hashable {

        public let name: String

        public let number: Int32

        public init(_ name: String, _ number: Int32) {
            self.name = name
            self.number = number
        }
    }
}
