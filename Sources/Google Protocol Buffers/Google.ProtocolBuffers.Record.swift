public import Byte
public import Google

extension Google.ProtocolBuffers {

    public struct Record: Sendable, Hashable {

        public var number: Google.ProtocolBuffers.FieldNumber

        public var payload: Payload

        public init(_ number: Google.ProtocolBuffers.FieldNumber, _ payload: Payload) {
            self.number = number
            self.payload = payload
        }
    }
}

extension Google.ProtocolBuffers.Record {

    public static func records(
        decoding bytes: [Byte],
        limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
    ) throws(Google.ProtocolBuffers.Error) -> [Self] {
        var reader = try Google.ProtocolBuffers.Reader(bytes, limits: limits)
        var records: [Self] = []
        while let tag = try reader.tag() {
            records.append(Self(tag.number, try reader.payload(of: tag)))
        }
        return records
    }
}
