internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat {

    enum Name {

        case field(String)

        case number(String)

        case `extension`(String)

        case any(resource: String, type: String)
    }
}
