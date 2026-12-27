internal import Binary
public import Byte
public import Google

extension Google.ProtocolBuffers {

    public struct Stream: Sendable {

        public let limits: Google.ProtocolBuffers.Limits

        var input: ArraySlice<Byte>

        public init(limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()) {
            self.limits = limits
            self.input = []
        }
    }
}

extension Google.ProtocolBuffers.Stream: Hashable {

    public static func == (left: Self, right: Self) -> Bool {
        left.input.startIndex == right.input.startIndex && left.limits == right.limits && left.input == right.input
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(input.startIndex)
        hasher.combine(limits)
        hasher.combine(input)
    }
}

extension Google.ProtocolBuffers.Stream {

    public var isAtEnd: Bool { input.isEmpty }

    public mutating func append(_ bytes: some Swift.Sequence<Byte>) {
        input.append(contentsOf: bytes)
    }

    public mutating func next() throws(Google.ProtocolBuffers.Error) -> [Byte]? {
        var rest = input
        let length: UInt64
        do throws(Binary.LEB128.Error) {
            length = try Binary.LEB128.Unsigned<UInt64>().parse(&rest)
        } catch {
            switch error {
            case .overflow: throw .varint(offset: input.startIndex)
            case .unterminated: return nil
            }
        }
        guard length <= limits.size else { throw .size(limit: limits.size) }
        guard length <= rest.count else { return nil }
        let body = Array(rest.prefix(Int(length)))
        input = rest.dropFirst(body.count)
        return body
    }

    public mutating func finish() throws(Google.ProtocolBuffers.Error) {
        guard isAtEnd else { throw .truncated(offset: input.startIndex) }
    }
}
