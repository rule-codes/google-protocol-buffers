public import Google

extension Google.ProtocolBuffers.Schema.Descriptors {

    struct Scope {

        let name: String

        let descriptor: Google.ProtocolBuffers.Message

        let features: Google.ProtocolBuffers.Features
    }
}
