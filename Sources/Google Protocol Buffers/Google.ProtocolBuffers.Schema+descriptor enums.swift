internal import Google

extension Google.ProtocolBuffers.Schema {

    static let edition = Enum(
        name: "google.protobuf.Edition",
        type: .closed,
        values: [
            Enum.Value("EDITION_UNKNOWN", 0),
            Enum.Value("EDITION_LEGACY", 900),
            Enum.Value("EDITION_PROTO2", 998),
            Enum.Value("EDITION_PROTO3", 999),
            Enum.Value("EDITION_2023", 1_000),
            Enum.Value("EDITION_2024", 1_001),
            Enum.Value("EDITION_2026", 1_002),
            Enum.Value("EDITION_UNSTABLE", 9_999),
            Enum.Value("EDITION_1_TEST_ONLY", 1),
            Enum.Value("EDITION_2_TEST_ONLY", 2),
            Enum.Value("EDITION_99997_TEST_ONLY", 99_997),
            Enum.Value("EDITION_99998_TEST_ONLY", 99_998),
            Enum.Value("EDITION_99999_TEST_ONLY", 99_999),
            Enum.Value("EDITION_MAX", 2_147_483_647),
        ]
    )

    static let symbolVisibility = Enum(
        name: "google.protobuf.SymbolVisibility",
        type: .closed,
        values: [
            Enum.Value("VISIBILITY_UNSET", 0),
            Enum.Value("VISIBILITY_LOCAL", 1),
            Enum.Value("VISIBILITY_EXPORT", 2),
        ]
    )

    static let extensionRangeOptionsVerificationState = Enum(
        name: "google.protobuf.ExtensionRangeOptions.VerificationState",
        type: .closed,
        values: [
            Enum.Value("DECLARATION", 0),
            Enum.Value("UNVERIFIED", 1),
        ]
    )

    static let fieldDescriptorProtoType = Enum(
        name: "google.protobuf.FieldDescriptorProto.Type",
        type: .closed,
        values: [
            Enum.Value("TYPE_DOUBLE", 1),
            Enum.Value("TYPE_FLOAT", 2),
            Enum.Value("TYPE_INT64", 3),
            Enum.Value("TYPE_UINT64", 4),
            Enum.Value("TYPE_INT32", 5),
            Enum.Value("TYPE_FIXED64", 6),
            Enum.Value("TYPE_FIXED32", 7),
            Enum.Value("TYPE_BOOL", 8),
            Enum.Value("TYPE_STRING", 9),
            Enum.Value("TYPE_GROUP", 10),
            Enum.Value("TYPE_MESSAGE", 11),
            Enum.Value("TYPE_BYTES", 12),
            Enum.Value("TYPE_UINT32", 13),
            Enum.Value("TYPE_ENUM", 14),
            Enum.Value("TYPE_SFIXED32", 15),
            Enum.Value("TYPE_SFIXED64", 16),
            Enum.Value("TYPE_SINT32", 17),
            Enum.Value("TYPE_SINT64", 18),
        ]
    )

    static let fieldDescriptorProtoLabel = Enum(
        name: "google.protobuf.FieldDescriptorProto.Label",
        type: .closed,
        values: [
            Enum.Value("LABEL_OPTIONAL", 1),
            Enum.Value("LABEL_REPEATED", 3),
            Enum.Value("LABEL_REQUIRED", 2),
        ]
    )

    static let fileOptionsOptimizeMode = Enum(
        name: "google.protobuf.FileOptions.OptimizeMode",
        type: .closed,
        values: [
            Enum.Value("SPEED", 1),
            Enum.Value("CODE_SIZE", 2),
            Enum.Value("LITE_RUNTIME", 3),
        ]
    )

    static let fieldOptionsCType = Enum(
        name: "google.protobuf.FieldOptions.CType",
        type: .closed,
        values: [
            Enum.Value("STRING", 0),
            Enum.Value("CORD", 1),
            Enum.Value("STRING_PIECE", 2),
        ]
    )

    static let fieldOptionsJSType = Enum(
        name: "google.protobuf.FieldOptions.JSType",
        type: .closed,
        values: [
            Enum.Value("JS_NORMAL", 0),
            Enum.Value("JS_STRING", 1),
            Enum.Value("JS_NUMBER", 2),
        ]
    )

    static let fieldOptionsOptionRetention = Enum(
        name: "google.protobuf.FieldOptions.OptionRetention",
        type: .closed,
        values: [
            Enum.Value("RETENTION_UNKNOWN", 0),
            Enum.Value("RETENTION_RUNTIME", 1),
            Enum.Value("RETENTION_SOURCE", 2),
        ]
    )

    static let fieldOptionsOptionTargetType = Enum(
        name: "google.protobuf.FieldOptions.OptionTargetType",
        type: .closed,
        values: [
            Enum.Value("TARGET_TYPE_UNKNOWN", 0),
            Enum.Value("TARGET_TYPE_FILE", 1),
            Enum.Value("TARGET_TYPE_EXTENSION_RANGE", 2),
            Enum.Value("TARGET_TYPE_MESSAGE", 3),
            Enum.Value("TARGET_TYPE_FIELD", 4),
            Enum.Value("TARGET_TYPE_ONEOF", 5),
            Enum.Value("TARGET_TYPE_ENUM", 6),
            Enum.Value("TARGET_TYPE_ENUM_ENTRY", 7),
            Enum.Value("TARGET_TYPE_SERVICE", 8),
            Enum.Value("TARGET_TYPE_METHOD", 9),
        ]
    )

    static let methodOptionsIdempotencyLevel = Enum(
        name: "google.protobuf.MethodOptions.IdempotencyLevel",
        type: .closed,
        values: [
            Enum.Value("IDEMPOTENCY_UNKNOWN", 0),
            Enum.Value("NO_SIDE_EFFECTS", 1),
            Enum.Value("IDEMPOTENT", 2),
        ]
    )

    static let featureSetFieldPresence = Enum(
        name: "google.protobuf.FeatureSet.FieldPresence",
        type: .closed,
        values: [
            Enum.Value("FIELD_PRESENCE_UNKNOWN", 0),
            Enum.Value("EXPLICIT", 1),
            Enum.Value("IMPLICIT", 2),
            Enum.Value("LEGACY_REQUIRED", 3),
        ]
    )

    static let featureSetEnumType = Enum(
        name: "google.protobuf.FeatureSet.EnumType",
        type: .closed,
        values: [
            Enum.Value("ENUM_TYPE_UNKNOWN", 0),
            Enum.Value("OPEN", 1),
            Enum.Value("CLOSED", 2),
        ]
    )

    static let featureSetRepeatedFieldEncoding = Enum(
        name: "google.protobuf.FeatureSet.RepeatedFieldEncoding",
        type: .closed,
        values: [
            Enum.Value("REPEATED_FIELD_ENCODING_UNKNOWN", 0),
            Enum.Value("PACKED", 1),
            Enum.Value("EXPANDED", 2),
        ]
    )

    static let featureSetUtf8Validation = Enum(
        name: "google.protobuf.FeatureSet.Utf8Validation",
        type: .closed,
        values: [
            Enum.Value("UTF8_VALIDATION_UNKNOWN", 0),
            Enum.Value("VERIFY", 2),
            Enum.Value("NONE", 3),
        ]
    )

    static let featureSetMessageEncoding = Enum(
        name: "google.protobuf.FeatureSet.MessageEncoding",
        type: .closed,
        values: [
            Enum.Value("MESSAGE_ENCODING_UNKNOWN", 0),
            Enum.Value("LENGTH_PREFIXED", 1),
            Enum.Value("DELIMITED", 2),
        ]
    )

    static let featureSetJsonFormat = Enum(
        name: "google.protobuf.FeatureSet.JsonFormat",
        type: .closed,
        values: [
            Enum.Value("JSON_FORMAT_UNKNOWN", 0),
            Enum.Value("ALLOW", 1),
            Enum.Value("LEGACY_BEST_EFFORT", 2),
        ]
    )

    static let featureSetEnforceNamingStyle = Enum(
        name: "google.protobuf.FeatureSet.EnforceNamingStyle",
        type: .closed,
        values: [
            Enum.Value("ENFORCE_NAMING_STYLE_UNKNOWN", 0),
            Enum.Value("STYLE2024", 1),
            Enum.Value("STYLE_LEGACY", 2),
            Enum.Value("STYLE2026", 3),
        ]
    )

    static let featureSetVisibilityFeatureDefaultSymbolVisibility = Enum(
        name: "google.protobuf.FeatureSet.VisibilityFeature.DefaultSymbolVisibility",
        type: .closed,
        values: [
            Enum.Value("DEFAULT_SYMBOL_VISIBILITY_UNKNOWN", 0),
            Enum.Value("EXPORT_ALL", 1),
            Enum.Value("EXPORT_TOP_LEVEL", 2),
            Enum.Value("LOCAL_ALL", 3),
            Enum.Value("STRICT", 4),
        ]
    )

    static let featureSetProtoLimitsFeatureEnforceProtoLimits = Enum(
        name: "google.protobuf.FeatureSet.ProtoLimitsFeature.EnforceProtoLimits",
        type: .closed,
        values: [
            Enum.Value("PROTO_LIMITS_UNKNOWN", 0),
            Enum.Value("LEGACY_NO_EXPLICIT_LIMITS", 1),
            Enum.Value("PROTO_LIMITS2026", 2),
        ]
    )

    static let generatedCodeInfoAnnotationSemantic = Enum(
        name: "google.protobuf.GeneratedCodeInfo.Annotation.Semantic",
        type: .closed,
        values: [
            Enum.Value("NONE", 0),
            Enum.Value("SET", 1),
            Enum.Value("ALIAS", 2),
        ]
    )
}
