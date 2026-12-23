internal import Byte
public import Google

extension Google.ProtocolBuffers.Schema {

    public static let wellKnown = Self(
        trusted: [
            Google.ProtocolBuffers.`Any`.type,
            Google.ProtocolBuffers.Duration.type,
            Google.ProtocolBuffers.Timestamp.type,
            Google.ProtocolBuffers.Struct.type,
            Google.ProtocolBuffers.Value.type,
            Google.ProtocolBuffers.ListValue.type,
            Google.ProtocolBuffers.FieldMask.type,
            Google.ProtocolBuffers.Empty.type,
            Google.ProtocolBuffers.Wrapper<Double>.type,
            Google.ProtocolBuffers.Wrapper<Float>.type,
            Google.ProtocolBuffers.Wrapper<Int64>.type,
            Google.ProtocolBuffers.Wrapper<UInt64>.type,
            Google.ProtocolBuffers.Wrapper<Int32>.type,
            Google.ProtocolBuffers.Wrapper<UInt32>.type,
            Google.ProtocolBuffers.Wrapper<Bool>.type,
            Google.ProtocolBuffers.Wrapper<String>.type,
            Google.ProtocolBuffers.Wrapper<[Byte]>.type,
        ],
        enums: [nullValue]
    )

    static let nullValue = Enum(
        name: "google.protobuf.NullValue",
        type: .open,
        values: [Enum.Value("NULL_VALUE", 0)]
    )
}
