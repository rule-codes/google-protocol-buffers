public import Google

extension Google.ProtocolBuffers.Features {

    public enum EnumType: Int32, Sendable, Hashable, CaseIterable {

        case open = 1

        case closed = 2
    }
}
