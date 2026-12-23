public import Google

extension Google.ProtocolBuffers.Features {

    public enum EnforceProtoLimits: Int32, Sendable, Hashable, CaseIterable {

        case legacyNoExplicitLimits = 1

        case protoLimits2026 = 2
    }
}
