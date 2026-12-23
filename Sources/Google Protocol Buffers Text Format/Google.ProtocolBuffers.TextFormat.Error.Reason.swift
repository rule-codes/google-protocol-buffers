public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Error {

    public enum Reason: Sendable, Hashable {

        case syntax(expected: String)

        case utf8

        case escape

        case type(name: String)

        case field(name: String)

        case duplicate(field: String)

        case oneof(name: String)

        case list(field: String)

        case value(field: String)

        case range(field: String)

        case required(field: String)

        case depth(limit: UInt32)

        case size(limit: UInt32)
    }
}
