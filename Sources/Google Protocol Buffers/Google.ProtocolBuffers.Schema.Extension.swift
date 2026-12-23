public import Google

extension Google.ProtocolBuffers.Schema {

    public struct Extension: Sendable, Hashable {

        public let extendee: String

        public let field: Field

        public init(of extendee: String, _ field: Field) {
            self.extendee = extendee
            self.field = field
        }
    }
}
