public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.JSON.Error {

    public enum Step: Sendable, Hashable {

        case field(String)

        case index(Int)

        case key(String)
    }
}
