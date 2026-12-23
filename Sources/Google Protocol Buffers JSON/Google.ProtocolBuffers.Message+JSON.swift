public import Google_Protocol_Buffers
public import IETF_RFC_8259

extension Google.ProtocolBuffers.Message {

    public init(
        json: IETF.RFC.`8259`.Value,
        as name: String,
        in schema: Google.ProtocolBuffers.Schema,
        options: Google.ProtocolBuffers.JSON.Options = Google.ProtocolBuffers.JSON.Options()
    ) throws(Google.ProtocolBuffers.JSON.Error) {
        let reader = Google.ProtocolBuffers.JSON.Reader(schema: schema, options: options)
        self = try reader.message(json, named: name, path: [], depth: 0)
        if let field = missing.first { throw Google.ProtocolBuffers.JSON.Error(.required(field: field)) }
    }

    public init(
        decodingJSON bytes: [Byte],
        as name: String,
        in schema: Google.ProtocolBuffers.Schema,
        options: Google.ProtocolBuffers.JSON.Options = Google.ProtocolBuffers.JSON.Options()
    ) throws(Google.ProtocolBuffers.JSON.Error) {
        guard bytes.count <= options.limits.size else {
            throw Google.ProtocolBuffers.JSON.Error(.size(limit: options.limits.size))
        }
        let json: IETF.RFC.`8259`.Value
        do throws(IETF.RFC.`8259`.Error) {
            json = try IETF.RFC.`8259`.Decode.parse(bytes)
        } catch {
            throw Google.ProtocolBuffers.JSON.Error(.syntax(error))
        }
        try self.init(json: json, as: name, in: schema, options: options)
    }

    public func json(
        in schema: Google.ProtocolBuffers.Schema,
        options: Google.ProtocolBuffers.JSON.Options = Google.ProtocolBuffers.JSON.Options()
    ) throws(Google.ProtocolBuffers.JSON.Error) -> IETF.RFC.`8259`.Value {
        if let field = missing.first { throw Google.ProtocolBuffers.JSON.Error(.required(field: field)) }
        let writer = Google.ProtocolBuffers.JSON.Writer(schema: schema, options: options)
        return try writer.message(self, path: [], depth: 0)
    }

    public func jsonBytes(
        in schema: Google.ProtocolBuffers.Schema,
        options: Google.ProtocolBuffers.JSON.Options = Google.ProtocolBuffers.JSON.Options()
    ) throws(Google.ProtocolBuffers.JSON.Error) -> [Byte] {
        let encoded = IETF.RFC.`8259`.Encode.encode(try json(in: schema, options: options))
        guard encoded.count <= options.limits.size else {
            throw Google.ProtocolBuffers.JSON.Error(.size(limit: options.limits.size))
        }
        return encoded.map { Byte(bitPattern: $0) }
    }
}
