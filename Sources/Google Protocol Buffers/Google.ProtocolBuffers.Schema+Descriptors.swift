public import Byte
public import Google

extension Google.ProtocolBuffers.Schema {

    public init(decoding bytes: [Byte], limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()) throws(Error) {
        let set: Google.ProtocolBuffers.Message
        do throws(Google.ProtocolBuffers.Error) {
            set = try Google.ProtocolBuffers.Message(
                decoding: bytes,
                as: "google.protobuf.FileDescriptorSet",
                in: .descriptor,
                limits: limits
            )
        } catch {
            throw .wire(error)
        }
        try self.init(set)
    }

    public init(_ set: Google.ProtocolBuffers.Message) throws(Error) {
        guard set.type.name == "google.protobuf.FileDescriptorSet" else { throw .unresolved(name: set.type.name) }
        var descriptors = Descriptors()
        for file in set.messages(1) {
            try descriptors.collect(file)
        }
        for scope in descriptors.scopes {
            try descriptors.read(scope)
        }
        for (`extension`, features) in descriptors.extensions {
            let extendee = Descriptors.path(`extension`.string(2) ?? "")
            let field = try descriptors.field(`extension`, features, in: [], prefix: "")
            descriptors.fields.append(Extension(of: extendee, field))
        }
        try self.init(messages: descriptors.messages, enums: descriptors.enums, extensions: descriptors.fields)
    }
}
