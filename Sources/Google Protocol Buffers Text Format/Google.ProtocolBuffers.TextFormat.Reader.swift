internal import Byte
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat {

    struct Reader {

        var scanner: Scanner

        let schema: Google.ProtocolBuffers.Schema

        let unknown: Unknown

        let limits: Google.ProtocolBuffers.Limits

        var depth: UInt32 = 0
    }
}

extension Google.ProtocolBuffers.TextFormat.Reader {

    mutating func document(_ name: String) throws(Google.ProtocolBuffers.TextFormat.Error) -> Google.ProtocolBuffers.Message {
        guard scanner.input.count <= limits.size else { throw scanner.error(.size(limit: limits.size)) }
        try scanner.validate()
        let message = try body(try empty(name), until: nil)
        if let field = message.missing.first { throw scanner.error(.required(field: field)) }
        return message
    }

    func empty(_ name: String) throws(Google.ProtocolBuffers.TextFormat.Error) -> Google.ProtocolBuffers.Message {
        do throws(Google.ProtocolBuffers.Error) {
            return try Google.ProtocolBuffers.Message(name, in: schema)
        } catch {
            throw scanner.error(.type(name: name))
        }
    }

    mutating func nested<Value>(_ read: (inout Self, Unicode.Scalar) throws(Google.ProtocolBuffers.TextFormat.Error) -> Value) throws(Google.ProtocolBuffers.TextFormat.Error) -> Value {
        let close: Unicode.Scalar
        if scanner.take("{") {
            close = "}"
        } else if scanner.take("<") {
            close = ">"
        } else {
            throw scanner.error(.syntax(expected: "'{' or '<'"))
        }
        guard depth < limits.depth else { throw scanner.error(.depth(limit: limits.depth)) }
        depth += 1
        let value = try read(&self, close)
        depth -= 1
        return value
    }

    mutating func isClosed(by close: Unicode.Scalar?) throws(Google.ProtocolBuffers.TextFormat.Error) -> Bool {
        guard let close else { return scanner.peek() == nil }
        if scanner.take(close) { return true }
        guard scanner.peek() != nil else { throw scanner.error(.syntax(expected: "'\(close)'")) }
        return false
    }

    mutating func separator() {
        if !scanner.take(";") { _ = scanner.take(",") }
    }

    mutating func list(_ element: (inout Self) throws(Google.ProtocolBuffers.TextFormat.Error) -> Void) throws(Google.ProtocolBuffers.TextFormat.Error) {
        try scanner.expect("[")
        if scanner.take("]") { return }
        repeat {
            try element(&self)
        } while scanner.take(",")
        try scanner.expect("]")
    }

    mutating func name() throws(Google.ProtocolBuffers.TextFormat.Error) -> Google.ProtocolBuffers.TextFormat.Name {
        guard let next = scanner.peek() else { throw scanner.error(.syntax(expected: "a field name")) }
        if Google.ProtocolBuffers.TextFormat.Scanner.isDigit(next) {
            guard case .decimal(let digits) = try scanner.number() else {
                throw scanner.error(.syntax(expected: "a decimal field number"))
            }
            return .number(digits)
        }
        guard next == UInt8(ascii: "[") else { return .field(try scanner.identifier()) }
        let start = scanner.offset
        let written = try scanner.bracketed()
        let slash = written.utf8.lastIndex(of: UInt8(ascii: "/"))
        let type = slash.map { String(written[written.utf8.index(after: $0)...]) } ?? written
        guard Google.ProtocolBuffers.TextFormat.Scanner.isTypeName(type), slash != written.utf8.startIndex else {
            throw scanner.error(.syntax(expected: "a type name in brackets"), at: start)
        }
        return slash == nil ? .extension(type) : .any(resource: written, type: type)
    }
}
