public import Byte
public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.Message {

    public init(
        text bytes: [Byte],
        as name: String,
        in schema: Google.ProtocolBuffers.Schema,
        unknown: Google.ProtocolBuffers.TextFormat.Unknown = .refuse,
        limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
    ) throws(Google.ProtocolBuffers.TextFormat.Error) {
        var reader = Google.ProtocolBuffers.TextFormat.Reader(
            scanner: Google.ProtocolBuffers.TextFormat.Scanner(bytes),
            schema: schema,
            unknown: unknown,
            limits: limits
        )
        self = try reader.document(name)
    }

    public init(
        text: String,
        as name: String,
        in schema: Google.ProtocolBuffers.Schema,
        unknown: Google.ProtocolBuffers.TextFormat.Unknown = .refuse,
        limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
    ) throws(Google.ProtocolBuffers.TextFormat.Error) {
        try self.init(text: [Byte](utf8: text), as: name, in: schema, unknown: unknown, limits: limits)
    }

    public func text(
        in schema: Google.ProtocolBuffers.Schema? = nil,
        layout: Google.ProtocolBuffers.TextFormat.Layout = .lines,
        limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
    ) throws(Google.ProtocolBuffers.Error) -> String {
        var writer = Google.ProtocolBuffers.TextFormat.Writer(schema: schema, layout: layout, limits: limits)
        try writer.write(self)
        return writer.text
    }
}
