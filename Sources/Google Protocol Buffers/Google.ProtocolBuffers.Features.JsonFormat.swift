public import Google

extension Google.ProtocolBuffers.Features {

    public enum JsonFormat: Int32, Sendable, Hashable, CaseIterable {

        case allow = 1

        case legacyBestEffort = 2
    }
}
