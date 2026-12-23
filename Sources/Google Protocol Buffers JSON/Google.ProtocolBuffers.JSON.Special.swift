internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.JSON {

    enum Special {

        case any

        case timestamp

        case duration

        case fieldMask

        case structure

        case value

        case list

        case wrapper(Google.ProtocolBuffers.Schema.Field.Kind)
    }
}

extension Google.ProtocolBuffers.JSON.Special {

    static let nullValue = "google.protobuf.NullValue"

    static let valueName = "google.protobuf.Value"

    init?(_ name: String) {
        switch name {
        case "google.protobuf.Any": self = .any
        case "google.protobuf.Timestamp": self = .timestamp
        case "google.protobuf.Duration": self = .duration
        case "google.protobuf.FieldMask": self = .fieldMask
        case "google.protobuf.Struct": self = .structure
        case Self.valueName: self = .value
        case "google.protobuf.ListValue": self = .list
        case "google.protobuf.DoubleValue": self = .wrapper(.double)
        case "google.protobuf.FloatValue": self = .wrapper(.float)
        case "google.protobuf.Int64Value": self = .wrapper(.int64)
        case "google.protobuf.UInt64Value": self = .wrapper(.uint64)
        case "google.protobuf.Int32Value": self = .wrapper(.int32)
        case "google.protobuf.UInt32Value": self = .wrapper(.uint32)
        case "google.protobuf.BoolValue": self = .wrapper(.bool)
        case "google.protobuf.StringValue": self = .wrapper(.string)
        case "google.protobuf.BytesValue": self = .wrapper(.bytes)
        default: return nil
        }
    }
}
