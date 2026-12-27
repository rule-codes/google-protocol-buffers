internal import Byte
internal import Google

extension Google.ProtocolBuffers.Message {

    func singular(_ number: Google.ProtocolBuffers.FieldNumber) -> Value? {
        guard case .singular(let value) = contents[number] else { return nil }
        return value
    }

    func string(_ number: Google.ProtocolBuffers.FieldNumber) -> String? {
        guard case .string(let value) = singular(number) else { return nil }
        return value
    }

    func text(_ number: Google.ProtocolBuffers.FieldNumber) -> String {
        string(number) ?? ""
    }

    func number(_ number: Google.ProtocolBuffers.FieldNumber) -> Int32 {
        int32(number) ?? 0
    }

    func int32(_ number: Google.ProtocolBuffers.FieldNumber) -> Int32? {
        guard case .int32(let value) = singular(number) else { return nil }
        return value
    }

    func int64(_ number: Google.ProtocolBuffers.FieldNumber) -> Int64? {
        guard case .int64(let value) = singular(number) else { return nil }
        return value
    }

    func bool(_ number: Google.ProtocolBuffers.FieldNumber) -> Bool? {
        guard case .bool(let value) = singular(number) else { return nil }
        return value
    }

    func choice<Choice: RawRepresentable<Int32>>(_ number: Google.ProtocolBuffers.FieldNumber) -> Choice? {
        guard case .enum(let value) = singular(number) else { return nil }
        return Choice(rawValue: value)
    }

    func message(_ number: Google.ProtocolBuffers.FieldNumber) -> Google.ProtocolBuffers.Message? {
        singular(number)?.message
    }

    func messages(_ number: Google.ProtocolBuffers.FieldNumber) -> [Google.ProtocolBuffers.Message] {
        guard case .repeated(let values) = contents[number] else { return [] }
        return values.compactMap(\.message)
    }

    mutating func put(_ content: Content, at number: Google.ProtocolBuffers.FieldNumber) {
        if let field = type.field(number) { store(content, at: field) }
    }

    mutating func put(_ value: Value, at number: Google.ProtocolBuffers.FieldNumber) {
        put(.singular(value), at: number)
    }

    func check(_ type: Google.ProtocolBuffers.Schema.Message) throws(Google.ProtocolBuffers.Error) {
        guard self.type.name == type.name else { throw .type(name: self.type.name) }
    }
}
