public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.Timestamp {

    public init?(jsonString: String) {
        guard let timestamp = Google.ProtocolBuffers.JSON.Temporal.timestamp(jsonString) else { return nil }
        self = timestamp
    }

    public var jsonString: String? { Google.ProtocolBuffers.JSON.Temporal.text(self) }
}
