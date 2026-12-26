public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.Timestamp {

    public init?(jsonText: String) {
        guard let timestamp = Google.ProtocolBuffers.JSON.Temporal.timestamp(jsonText) else { return nil }
        self = timestamp
    }

    public var jsonText: String? { Google.ProtocolBuffers.JSON.Temporal.text(self) }
}
