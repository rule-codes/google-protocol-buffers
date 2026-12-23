public import Google

extension Google.ProtocolBuffers.Schema.Field {

    public enum Cardinality: Sendable, Hashable {

        case singular(Google.ProtocolBuffers.Features.FieldPresence)

        case repeated(Google.ProtocolBuffers.Features.RepeatedFieldEncoding)

        case map(key: Kind)
    }
}
