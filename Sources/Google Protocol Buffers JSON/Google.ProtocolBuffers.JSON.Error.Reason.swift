public import Google_Protocol_Buffers
public import IETF_RFC_8259

extension Google.ProtocolBuffers.JSON.Error {

    public enum Reason: Swift.Error, Hashable {

        case syntax(IETF.RFC.`8259`.Error)

        case wire(Google.ProtocolBuffers.Error)

        case type(name: String)

        case field(name: String)

        case expected(Shape)

        case number

        case range

        case name(String)

        case null

        case format

        case required(field: String)

        case depth(limit: UInt32)

        case size(limit: UInt32)

        case unrepresentable
    }
}
