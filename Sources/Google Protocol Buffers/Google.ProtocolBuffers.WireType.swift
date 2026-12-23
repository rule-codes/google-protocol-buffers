public import Google

extension Google.ProtocolBuffers {

    public enum WireType: UInt8, Sendable, Hashable, CaseIterable {

        case varint = 0

        case i64 = 1

        case len = 2

        case sgroup = 3

        case egroup = 4

        case i32 = 5
    }
}
