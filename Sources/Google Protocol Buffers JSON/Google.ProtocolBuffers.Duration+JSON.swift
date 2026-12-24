public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.Duration {

    public init?(jsonString: String) {
        guard let duration = Google.ProtocolBuffers.JSON.Temporal.duration(jsonString) else { return nil }
        self = duration
    }

    public var jsonString: String { Google.ProtocolBuffers.JSON.Temporal.text(self) }
}
