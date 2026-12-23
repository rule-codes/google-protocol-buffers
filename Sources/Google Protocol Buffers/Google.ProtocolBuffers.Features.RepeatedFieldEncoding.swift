public import Google

extension Google.ProtocolBuffers.Features {

    public enum RepeatedFieldEncoding: Int32, Sendable, Hashable, CaseIterable {

        case packed = 1

        case expanded = 2
    }
}
