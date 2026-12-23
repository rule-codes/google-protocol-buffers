public import Google

extension Google.ProtocolBuffers.Features {

    public enum FieldPresence: Int32, Sendable, Hashable, CaseIterable {

        case explicit = 1

        case implicit = 2

        case legacyRequired = 3
    }
}
