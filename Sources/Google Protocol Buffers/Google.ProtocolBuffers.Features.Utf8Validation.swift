public import Google

extension Google.ProtocolBuffers.Features {

    public enum Utf8Validation: Int32, Sendable, Hashable, CaseIterable {

        case verify = 2

        case none = 3
    }
}
