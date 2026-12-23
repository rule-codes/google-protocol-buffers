internal import Binary
public import Byte
public import Google

extension Google.ProtocolBuffers {

    public struct Writer: Sendable, Hashable {

        public private(set) var bytes: [Byte]

        public init() {
            self.bytes = []
        }
    }
}

extension Google.ProtocolBuffers.Writer {

    public mutating func tag(_ tag: Google.ProtocolBuffers.Tag) {
        varint(Google.ProtocolBuffers.Varint(tag.encoded))
    }

    public mutating func varint(_ varint: Google.ProtocolBuffers.Varint) {
        bytes.append(contentsOf: [Byte](leb128: varint.uint64))
    }

    public mutating func i32(_ value: UInt32) {
        fixed(value)
    }

    public mutating func i64(_ value: UInt64) {
        fixed(value)
    }

    public mutating func len(_ body: [Byte]) {
        varint(Google.ProtocolBuffers.Varint(UInt64(body.count)))
        bytes.append(contentsOf: body)
    }

    public mutating func payload(_ payload: Google.ProtocolBuffers.Record.Payload) {
        switch payload {
        case .varint(let value):
            varint(value)

        case .i64(let value):
            i64(value)

        case .len(let body):
            len(body)

        case .group(let records):
            for inner in records {
                record(inner)
            }

        case .i32(let value):
            i32(value)
        }
    }

    public mutating func record(_ record: Google.ProtocolBuffers.Record) {
        tag(Google.ProtocolBuffers.Tag(record.number, record.payload.wireType))
        payload(record.payload)
        if record.payload.wireType == .sgroup {
            tag(Google.ProtocolBuffers.Tag(record.number, .egroup))
        }
    }

    private mutating func fixed(_ value: some FixedWidthInteger) {
        for shift in stride(from: 0, to: value.bitWidth, by: 8) {
            bytes.append(Byte(bitPattern: UInt8(truncatingIfNeeded: value >> shift)))
        }
    }
}
