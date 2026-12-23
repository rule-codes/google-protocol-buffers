public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.JSON.Error {

    public enum Shape: Sendable, Hashable {

        case object

        case array

        case string

        case number

        case bool
    }
}
