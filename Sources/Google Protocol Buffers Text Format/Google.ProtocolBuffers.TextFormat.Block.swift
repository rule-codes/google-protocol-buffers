internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat {

    struct Block {

        var message: Google.ProtocolBuffers.Message

        var repeated: [Google.ProtocolBuffers.FieldNumber: [Google.ProtocolBuffers.Message.Value]] = [:]

        var maps: [Google.ProtocolBuffers.FieldNumber: [Google.ProtocolBuffers.Message.MapKey: Google.ProtocolBuffers.Message.Value]] = [:]

        var seen: Set<Google.ProtocolBuffers.FieldNumber> = []

        var oneofs: Set<String> = []

        var isExpanded = false
    }
}
