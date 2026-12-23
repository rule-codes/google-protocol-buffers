public import Google

extension Google.ProtocolBuffers {

    public enum Error: Swift.Error, Hashable {

        case truncated(offset: Int)

        case varint(offset: Int)

        case tag(offset: Int)

        case group(offset: Int)

        case depth(limit: UInt32)

        case size(limit: UInt32)

        case utf8(field: String)

        case required(field: String)

        case type(name: String)

        case value(type: String)
    }
}
