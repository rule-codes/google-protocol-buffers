internal import Binary
public import Byte
public import Google

extension Google.ProtocolBuffers {

    public struct Reader: Sendable {

        public let limits: Google.ProtocolBuffers.Limits

        public let depth: UInt32

        var input: ArraySlice<Byte>

        init(_ input: ArraySlice<Byte>, limits: Google.ProtocolBuffers.Limits, depth: UInt32) {
            self.input = input
            self.limits = limits
            self.depth = depth
        }
    }
}

extension Google.ProtocolBuffers.Reader: Hashable {

    public static func == (left: Self, right: Self) -> Bool {
        left.offset == right.offset && left.depth == right.depth && left.limits == right.limits && left.input == right.input
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(offset)
        hasher.combine(depth)
        hasher.combine(limits)
        hasher.combine(input)
    }
}

extension Google.ProtocolBuffers.Reader {

    public init(
        _ bytes: [Byte],
        limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
    ) throws(Google.ProtocolBuffers.Error) {
        try limits.check(size: bytes.count)
        self.init(bytes[...], limits: limits, depth: 0)
    }

    public var offset: Int { input.startIndex }

    public var isAtEnd: Bool { input.isEmpty }

    public mutating func tag() throws(Google.ProtocolBuffers.Error) -> Google.ProtocolBuffers.Tag? {
        guard !isAtEnd else { return nil }
        let start = offset
        let encoded: UInt32 = try integer()
        guard let tag = Google.ProtocolBuffers.Tag(encoded: encoded) else { throw .tag(offset: start) }
        return tag
    }

    public mutating func varint() throws(Google.ProtocolBuffers.Error) -> Google.ProtocolBuffers.Varint {
        Google.ProtocolBuffers.Varint(try integer() as UInt64)
    }

    public mutating func i32() throws(Google.ProtocolBuffers.Error) -> UInt32 {
        try fixed()
    }

    public mutating func i64() throws(Google.ProtocolBuffers.Error) -> UInt64 {
        try fixed()
    }

    public mutating func len() throws(Google.ProtocolBuffers.Error) -> ArraySlice<Byte> {
        let start = offset
        let length = try varint().uint64
        guard length <= limits.size else { throw .size(limit: limits.size) }
        guard length <= input.count else { throw .truncated(offset: start) }
        let body = input.prefix(Int(length))
        input = input.dropFirst(body.count)
        return body
    }

    public mutating func message() throws(Google.ProtocolBuffers.Error) -> Self {
        let deeper = try limits.deeper(than: depth)
        return Self(try len(), limits: limits, depth: deeper)
    }

    public mutating func payload(
        of tag: Google.ProtocolBuffers.Tag
    ) throws(Google.ProtocolBuffers.Error) -> Google.ProtocolBuffers.Record.Payload {
        switch tag.wireType {
        case .varint:
            return .varint(try varint())

        case .i64:
            return .i64(try i64())

        case .len:
            return .len(Array(try len()))

        case .i32:
            return .i32(try i32())

        case .egroup:
            throw .group(offset: offset)

        case .sgroup:
            var records: [Google.ProtocolBuffers.Record] = []
            try group(tag.number) { inner, reader throws(Google.ProtocolBuffers.Error) in
                records.append(Google.ProtocolBuffers.Record(inner.number, try reader.payload(of: inner)))
            }
            return .group(records)
        }
    }

    public mutating func group(
        _ number: Google.ProtocolBuffers.FieldNumber,
        _ body: (Google.ProtocolBuffers.Tag, inout Self) throws(Google.ProtocolBuffers.Error) -> Void
    ) throws(Google.ProtocolBuffers.Error) {
        var inner = Self(input, limits: limits, depth: try limits.deeper(than: depth))
        while true {
            let start = inner.offset
            guard let tag = try inner.tag() else { throw .truncated(offset: start) }
            if tag.wireType == .egroup {
                guard tag.number == number else { throw .group(offset: start) }
                input = inner.input
                return
            }
            try body(tag, &inner)
        }
    }
}

extension Google.ProtocolBuffers.Reader {

    private mutating func integer<Value: UnsignedInteger & FixedWidthInteger>()
        throws(Google.ProtocolBuffers.Error) -> Value
    {
        let start = offset
        do throws(Binary.LEB128.Error) {
            return try Binary.LEB128.Unsigned<Value>().parse(&input)
        } catch {
            switch error {
            case .overflow: throw .varint(offset: start)
            case .unterminated: throw .truncated(offset: start)
            }
        }
    }

    private mutating func fixed<Value: FixedWidthInteger>() throws(Google.ProtocolBuffers.Error) -> Value {
        let width = Value.bitWidth / 8
        guard input.count >= width else { throw .truncated(offset: offset) }
        var value: Value = 0
        for byte in input.prefix(width).reversed() {
            value = value << 8 | Value(truncatingIfNeeded: byte.bitPattern)
        }
        input = input.dropFirst(width)
        return value
    }
}
