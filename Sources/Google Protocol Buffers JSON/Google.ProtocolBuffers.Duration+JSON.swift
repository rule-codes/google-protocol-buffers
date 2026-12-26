public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.Duration {

    public init?(jsonText: String) {
        guard let duration = Google.ProtocolBuffers.JSON.Temporal.duration(jsonText) else { return nil }
        self = duration
    }

    public var jsonText: String { Google.ProtocolBuffers.JSON.Temporal.text(self) }
}
