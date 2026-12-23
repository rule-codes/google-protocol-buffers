public import Google

extension Google.ProtocolBuffers.Features {

    public enum MessageEncoding: Int32, Sendable, Hashable, CaseIterable {

        case lengthPrefixed = 1

        case delimited = 2
    }
}
