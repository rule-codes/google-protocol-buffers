public import Byte
public import Google

extension Google.ProtocolBuffers.Record {

    public enum Payload: Sendable, Hashable {

        case varint(Google.ProtocolBuffers.Varint)

        case i64(UInt64)

        case len([Byte])

        case group([Google.ProtocolBuffers.Record])

        case i32(UInt32)
    }
}

extension Google.ProtocolBuffers.Record.Payload {

    public var wireType: Google.ProtocolBuffers.WireType {
        switch self {
        case .varint: .varint
        case .i64: .i64
        case .len: .len
        case .group: .sgroup
        case .i32: .i32
        }
    }
}
