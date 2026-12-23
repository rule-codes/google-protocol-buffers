internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Reader {

    mutating func discard() throws(Google.ProtocolBuffers.TextFormat.Error) {
        let isColon = scanner.take(":")
        switch scanner.peek() {
        case UInt8(ascii: "{"), UInt8(ascii: "<"):
            try discardMessage()

        case UInt8(ascii: "["):
            try list { reader throws(Google.ProtocolBuffers.TextFormat.Error) in
                if reader.scanner.peek() == UInt8(ascii: "{") || reader.scanner.peek() == UInt8(ascii: "<") {
                    try reader.discardMessage()
                } else {
                    guard isColon else { throw reader.scanner.error(.syntax(expected: "':'")) }
                    try reader.discardScalar()
                }
            }

        default:
            guard isColon else { throw scanner.error(.syntax(expected: "':'")) }
            try discardScalar()
        }
    }

    private mutating func discardMessage() throws(Google.ProtocolBuffers.TextFormat.Error) {
        try nested { reader, close throws(Google.ProtocolBuffers.TextFormat.Error) in
            while try !reader.isClosed(by: close) {
                _ = try reader.name()
                try reader.discard()
                reader.separator()
            }
        }
    }

    private mutating func discardScalar() throws(Google.ProtocolBuffers.TextFormat.Error) {
        scanner.skip()
        if scanner.isAtString {
            _ = try scanner.string()
            return
        }
        _ = scanner.take("-")
        scanner.skip()
        if scanner.isAtIdentifier {
            _ = try scanner.identifier()
        } else {
            _ = try scanner.number()
        }
    }
}
