public import Google

extension Google.ProtocolBuffers.Schema {

    public enum Error: Swift.Error, Hashable {

        case duplicate(name: String)

        case unresolved(name: String)

        case number(field: String)

        case mapKey(field: String)

        case mapValue(field: String)

        case oneof(field: String)

        case defaultValue(field: String)

        case enumValues(name: String)

        case edition(file: String)

        case feature(number: Google.ProtocolBuffers.FieldNumber)

        case messageSet(name: String)

        case wire(Google.ProtocolBuffers.Error)
    }
}
