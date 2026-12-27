public import Google

extension Google.ProtocolBuffers.Message {

    public enum Content: Sendable, Hashable {

        case singular(Value)

        case repeated([Value])

        case map([MapKey: Value])
    }
}

extension Google.ProtocolBuffers.Message.Content {

    var messages: [Google.ProtocolBuffers.Message] {
        switch self {
        case .singular(let value): value.message.map { [$0] } ?? []
        case .repeated(let values): values.compactMap(\.message)
        case .map(let entries): entries.sorted { $0.key < $1.key }.compactMap(\.value.message)
        }
    }

    mutating func append(_ value: Google.ProtocolBuffers.Message.Value) {
        if case .repeated(var values) = self {
            self = .repeated([])
            values.append(value)
            self = .repeated(values)
        }
    }

    mutating func insert(_ value: Google.ProtocolBuffers.Message.Value, for key: Google.ProtocolBuffers.Message.MapKey) {
        if case .map(var entries) = self {
            self = .map([:])
            entries[key] = value
            self = .map(entries)
        }
    }
}
