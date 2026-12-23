public import Google

extension Google.ProtocolBuffers.Message {

    public enum Error: Swift.Error, Hashable {

        case name(String)

        case number(Google.ProtocolBuffers.FieldNumber)

        case mismatch(field: String)

        case type(name: String)
    }
}
