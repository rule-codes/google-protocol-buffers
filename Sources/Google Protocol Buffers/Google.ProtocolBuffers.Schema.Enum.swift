public import Google

extension Google.ProtocolBuffers.Schema {

    public struct Enum: Sendable, Hashable {

        public let name: String

        public let type: Google.ProtocolBuffers.Features.EnumType

        public let values: [Value]

        let numbers: Set<Int32>

        public init(name: String, type: Google.ProtocolBuffers.Features.EnumType, values: [Value]) {
            self.name = name
            self.type = type
            self.values = values
            self.numbers = Set(values.map(\.number))
        }
    }
}

extension Google.ProtocolBuffers.Schema.Enum {

    public func holds(_ number: Int32) -> Bool {
        type == .open || numbers.contains(number)
    }

    func check() throws(Google.ProtocolBuffers.Schema.Error) {
        guard let first = values.first, type == .closed || first.number == 0 else {
            throw .enumValues(name: name)
        }
        guard Set(values.map(\.name)).count == values.count else { throw .enumValues(name: name) }
    }
}
