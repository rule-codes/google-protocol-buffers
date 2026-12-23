internal import Google

extension Google.ProtocolBuffers.Schema {

    static let fileDescriptorSet = Message(
        name: "google.protobuf.FileDescriptorSet",
        fields: [
            Field("file", 1, .message("google.protobuf.FileDescriptorProto"), .repeated(.expanded))
        ],
        extensionRanges: [536_000_000...536_000_000]
    )

    static let fileDescriptorProto = Message(
        name: "google.protobuf.FileDescriptorProto",
        fields: [
            Field("name", 1, .string(.none)),
            Field("package", 2, .string(.none)),
            Field("dependency", 3, .string(.none), .repeated(.expanded)),
            Field("public_dependency", 10, .int32, .repeated(.expanded)),
            Field("weak_dependency", 11, .int32, .repeated(.expanded)),
            Field("option_dependency", 15, .string(.none), .repeated(.expanded)),
            Field("message_type", 4, .message("google.protobuf.DescriptorProto"), .repeated(.expanded)),
            Field("enum_type", 5, .message("google.protobuf.EnumDescriptorProto"), .repeated(.expanded)),
            Field("service", 6, .message("google.protobuf.ServiceDescriptorProto"), .repeated(.expanded)),
            Field("extension", 7, .message("google.protobuf.FieldDescriptorProto"), .repeated(.expanded)),
            Field("options", 8, .message("google.protobuf.FileOptions")),
            Field("source_code_info", 9, .message("google.protobuf.SourceCodeInfo")),
            Field("syntax", 12, .string(.none)),
            Field("edition", 14, .enum(edition)),
        ]
    )

    static let descriptorProto = Message(
        name: "google.protobuf.DescriptorProto",
        fields: [
            Field("name", 1, .string(.none)),
            Field("field", 2, .message("google.protobuf.FieldDescriptorProto"), .repeated(.expanded)),
            Field("extension", 6, .message("google.protobuf.FieldDescriptorProto"), .repeated(.expanded)),
            Field("nested_type", 3, .message("google.protobuf.DescriptorProto"), .repeated(.expanded)),
            Field("enum_type", 4, .message("google.protobuf.EnumDescriptorProto"), .repeated(.expanded)),
            Field("extension_range", 5, .message("google.protobuf.DescriptorProto.ExtensionRange"), .repeated(.expanded)),
            Field("oneof_decl", 8, .message("google.protobuf.OneofDescriptorProto"), .repeated(.expanded)),
            Field("options", 7, .message("google.protobuf.MessageOptions")),
            Field("reserved_range", 9, .message("google.protobuf.DescriptorProto.ReservedRange"), .repeated(.expanded)),
            Field("reserved_name", 10, .string(.none), .repeated(.expanded)),
            Field("visibility", 11, .enum(symbolVisibility)),
        ]
    )

    static let descriptorProtoExtensionRange = Message(
        name: "google.protobuf.DescriptorProto.ExtensionRange",
        fields: [
            Field("start", 1, .int32),
            Field("end", 2, .int32),
            Field("options", 3, .message("google.protobuf.ExtensionRangeOptions")),
        ]
    )

    static let descriptorProtoReservedRange = Message(
        name: "google.protobuf.DescriptorProto.ReservedRange",
        fields: [
            Field("start", 1, .int32),
            Field("end", 2, .int32),
        ]
    )

    static let extensionRangeOptions = Message(
        name: "google.protobuf.ExtensionRangeOptions",
        fields: [
            Field("uninterpreted_option", 999, .message("google.protobuf.UninterpretedOption"), .repeated(.expanded)),
            Field("declaration", 2, .message("google.protobuf.ExtensionRangeOptions.Declaration"), .repeated(.expanded)),
            Field("features", 50, .message("google.protobuf.FeatureSet")),
            Field("verification", 3, .enum(extensionRangeOptionsVerificationState), default: .enum(1)),
        ],
        extensionRanges: [990...998, 1_000...Google.ProtocolBuffers.FieldNumber.maximum]
    )

    static let extensionRangeOptionsDeclaration = Message(
        name: "google.protobuf.ExtensionRangeOptions.Declaration",
        fields: [
            Field("number", 1, .int32),
            Field("full_name", 2, .string(.none)),
            Field("type", 3, .string(.none)),
            Field("reserved", 5, .bool),
            Field("repeated", 6, .bool),
        ]
    )

    static let fieldDescriptorProto = Message(
        name: "google.protobuf.FieldDescriptorProto",
        fields: [
            Field("name", 1, .string(.none)),
            Field("number", 3, .int32),
            Field("label", 4, .enum(fieldDescriptorProtoLabel)),
            Field("type", 5, .enum(fieldDescriptorProtoType)),
            Field("type_name", 6, .string(.none)),
            Field("extendee", 2, .string(.none)),
            Field("default_value", 7, .string(.none)),
            Field("oneof_index", 9, .int32),
            Field("json_name", 10, .string(.none)),
            Field("options", 8, .message("google.protobuf.FieldOptions")),
            Field("proto3_optional", 17, .bool),
        ]
    )

    static let oneofDescriptorProto = Message(
        name: "google.protobuf.OneofDescriptorProto",
        fields: [
            Field("name", 1, .string(.none)),
            Field("options", 2, .message("google.protobuf.OneofOptions")),
        ]
    )

    static let enumDescriptorProto = Message(
        name: "google.protobuf.EnumDescriptorProto",
        fields: [
            Field("name", 1, .string(.none)),
            Field("value", 2, .message("google.protobuf.EnumValueDescriptorProto"), .repeated(.expanded)),
            Field("options", 3, .message("google.protobuf.EnumOptions")),
            Field("reserved_range", 4, .message("google.protobuf.EnumDescriptorProto.EnumReservedRange"), .repeated(.expanded)),
            Field("reserved_name", 5, .string(.none), .repeated(.expanded)),
            Field("visibility", 6, .enum(symbolVisibility)),
        ]
    )

    static let enumDescriptorProtoEnumReservedRange = Message(
        name: "google.protobuf.EnumDescriptorProto.EnumReservedRange",
        fields: [
            Field("start", 1, .int32),
            Field("end", 2, .int32),
        ]
    )

    static let enumValueDescriptorProto = Message(
        name: "google.protobuf.EnumValueDescriptorProto",
        fields: [
            Field("name", 1, .string(.none)),
            Field("number", 2, .int32),
            Field("options", 3, .message("google.protobuf.EnumValueOptions")),
        ]
    )

    static let serviceDescriptorProto = Message(
        name: "google.protobuf.ServiceDescriptorProto",
        fields: [
            Field("name", 1, .string(.none)),
            Field("method", 2, .message("google.protobuf.MethodDescriptorProto"), .repeated(.expanded)),
            Field("options", 3, .message("google.protobuf.ServiceOptions")),
        ],
        reservedNames: ["stream"]
    )

    static let methodDescriptorProto = Message(
        name: "google.protobuf.MethodDescriptorProto",
        fields: [
            Field("name", 1, .string(.none)),
            Field("input_type", 2, .string(.none)),
            Field("output_type", 3, .string(.none)),
            Field("options", 4, .message("google.protobuf.MethodOptions")),
            Field("client_streaming", 5, .bool, default: .bool(false)),
            Field("server_streaming", 6, .bool, default: .bool(false)),
        ]
    )

    static let fileOptions = Message(
        name: "google.protobuf.FileOptions",
        fields: [
            Field("java_package", 1, .string(.none)),
            Field("java_outer_classname", 8, .string(.none)),
            Field("java_multiple_files", 10, .bool, default: .bool(false)),
            Field("java_generate_equals_and_hash", 20, .bool),
            Field("java_string_check_utf8", 27, .bool, default: .bool(false)),
            Field("optimize_for", 9, .enum(fileOptionsOptimizeMode), default: .enum(1)),
            Field("go_package", 11, .string(.none)),
            Field("cc_generic_services", 16, .bool, default: .bool(false)),
            Field("java_generic_services", 17, .bool, default: .bool(false)),
            Field("py_generic_services", 18, .bool, default: .bool(false)),
            Field("deprecated", 23, .bool, default: .bool(false)),
            Field("cc_enable_arenas", 31, .bool, default: .bool(true)),
            Field("objc_class_prefix", 36, .string(.none)),
            Field("csharp_namespace", 37, .string(.none)),
            Field("swift_prefix", 39, .string(.none)),
            Field("php_class_prefix", 40, .string(.none)),
            Field("php_namespace", 41, .string(.none)),
            Field("php_metadata_namespace", 44, .string(.none)),
            Field("ruby_package", 45, .string(.none)),
            Field("features", 50, .message("google.protobuf.FeatureSet")),
            Field("uninterpreted_option", 999, .message("google.protobuf.UninterpretedOption"), .repeated(.expanded)),
        ],
        extensionRanges: [990...998, 1_000...Google.ProtocolBuffers.FieldNumber.maximum],
        reservedNames: ["php_generic_services"]
    )

    static let messageOptions = Message(
        name: "google.protobuf.MessageOptions",
        fields: [
            Field("message_set_wire_format", 1, .bool, default: .bool(false)),
            Field("no_standard_descriptor_accessor", 2, .bool, default: .bool(false)),
            Field("deprecated", 3, .bool, default: .bool(false)),
            Field("map_entry", 7, .bool),
            Field("deprecated_legacy_json_field_conflicts", 11, .bool),
            Field("features", 12, .message("google.protobuf.FeatureSet")),
            Field("uninterpreted_option", 999, .message("google.protobuf.UninterpretedOption"), .repeated(.expanded)),
        ],
        extensionRanges: [990...998, 1_000...Google.ProtocolBuffers.FieldNumber.maximum]
    )

    static let fieldOptions = Message(
        name: "google.protobuf.FieldOptions",
        fields: [
            Field("ctype", 1, .enum(fieldOptionsCType), default: .enum(0)),
            Field("packed", 2, .bool),
            Field("jstype", 6, .enum(fieldOptionsJSType), default: .enum(0)),
            Field("lazy", 5, .bool, default: .bool(false)),
            Field("unverified_lazy", 15, .bool, default: .bool(false)),
            Field("deprecated", 3, .bool, default: .bool(false)),
            Field("weak", 10, .bool, default: .bool(false)),
            Field("debug_redact", 16, .bool, default: .bool(false)),
            Field("retention", 17, .enum(fieldOptionsOptionRetention)),
            Field("targets", 19, .enum(fieldOptionsOptionTargetType), .repeated(.expanded)),
            Field("edition_defaults", 20, .message("google.protobuf.FieldOptions.EditionDefault"), .repeated(.expanded)),
            Field("features", 21, .message("google.protobuf.FeatureSet")),
            Field("feature_support", 22, .message("google.protobuf.FieldOptions.FeatureSupport")),
            Field("uninterpreted_option", 999, .message("google.protobuf.UninterpretedOption"), .repeated(.expanded)),
        ],
        extensionRanges: [990...998, 1_000...Google.ProtocolBuffers.FieldNumber.maximum]
    )

    static let fieldOptionsEditionDefault = Message(
        name: "google.protobuf.FieldOptions.EditionDefault",
        fields: [
            Field("edition", 3, .enum(edition)),
            Field("value", 2, .string(.none)),
        ]
    )

    static let fieldOptionsFeatureSupport = Message(
        name: "google.protobuf.FieldOptions.FeatureSupport",
        fields: [
            Field("edition_introduced", 1, .enum(edition)),
            Field("edition_deprecated", 2, .enum(edition)),
            Field("deprecation_warning", 3, .string(.none)),
            Field("edition_removed", 4, .enum(edition)),
            Field("removal_error", 5, .string(.none)),
        ]
    )

    static let oneofOptions = Message(
        name: "google.protobuf.OneofOptions",
        fields: [
            Field("features", 1, .message("google.protobuf.FeatureSet")),
            Field("uninterpreted_option", 999, .message("google.protobuf.UninterpretedOption"), .repeated(.expanded)),
        ],
        extensionRanges: [990...998, 1_000...Google.ProtocolBuffers.FieldNumber.maximum]
    )

    static let enumOptions = Message(
        name: "google.protobuf.EnumOptions",
        fields: [
            Field("allow_alias", 2, .bool),
            Field("deprecated", 3, .bool, default: .bool(false)),
            Field("deprecated_legacy_json_field_conflicts", 6, .bool),
            Field("features", 7, .message("google.protobuf.FeatureSet")),
            Field("uninterpreted_option", 999, .message("google.protobuf.UninterpretedOption"), .repeated(.expanded)),
        ],
        extensionRanges: [990...998, 1_000...Google.ProtocolBuffers.FieldNumber.maximum]
    )

    static let enumValueOptions = Message(
        name: "google.protobuf.EnumValueOptions",
        fields: [
            Field("deprecated", 1, .bool, default: .bool(false)),
            Field("features", 2, .message("google.protobuf.FeatureSet")),
            Field("debug_redact", 3, .bool, default: .bool(false)),
            Field("feature_support", 4, .message("google.protobuf.FieldOptions.FeatureSupport")),
            Field("uninterpreted_option", 999, .message("google.protobuf.UninterpretedOption"), .repeated(.expanded)),
        ],
        extensionRanges: [990...998, 1_000...Google.ProtocolBuffers.FieldNumber.maximum]
    )

    static let serviceOptions = Message(
        name: "google.protobuf.ServiceOptions",
        fields: [
            Field("features", 34, .message("google.protobuf.FeatureSet")),
            Field("deprecated", 33, .bool, default: .bool(false)),
            Field("uninterpreted_option", 999, .message("google.protobuf.UninterpretedOption"), .repeated(.expanded)),
        ],
        extensionRanges: [990...998, 1_000...Google.ProtocolBuffers.FieldNumber.maximum]
    )

    static let methodOptions = Message(
        name: "google.protobuf.MethodOptions",
        fields: [
            Field("deprecated", 33, .bool, default: .bool(false)),
            Field("idempotency_level", 34, .enum(methodOptionsIdempotencyLevel), default: .enum(0)),
            Field("features", 35, .message("google.protobuf.FeatureSet")),
            Field("uninterpreted_option", 999, .message("google.protobuf.UninterpretedOption"), .repeated(.expanded)),
        ],
        extensionRanges: [990...998, 1_000...Google.ProtocolBuffers.FieldNumber.maximum]
    )

    static let uninterpretedOption = Message(
        name: "google.protobuf.UninterpretedOption",
        fields: [
            Field("name", 2, .message("google.protobuf.UninterpretedOption.NamePart"), .repeated(.expanded)),
            Field("identifier_value", 3, .string(.none)),
            Field("positive_int_value", 4, .uint64),
            Field("negative_int_value", 5, .int64),
            Field("double_value", 6, .double),
            Field("string_value", 7, .bytes),
            Field("aggregate_value", 8, .string(.none)),
        ]
    )

    static let uninterpretedOptionNamePart = Message(
        name: "google.protobuf.UninterpretedOption.NamePart",
        fields: [
            Field("name_part", 1, .string(.none), .singular(.legacyRequired)),
            Field("is_extension", 2, .bool, .singular(.legacyRequired)),
        ]
    )

    static let featureSet = Message(
        name: "google.protobuf.FeatureSet",
        fields: [
            Field("field_presence", 1, .enum(featureSetFieldPresence)),
            Field("enum_type", 2, .enum(featureSetEnumType)),
            Field("repeated_field_encoding", 3, .enum(featureSetRepeatedFieldEncoding)),
            Field("utf8_validation", 4, .enum(featureSetUtf8Validation)),
            Field("message_encoding", 5, .enum(featureSetMessageEncoding)),
            Field("json_format", 6, .enum(featureSetJsonFormat)),
            Field("enforce_naming_style", 7, .enum(featureSetEnforceNamingStyle)),
            Field("default_symbol_visibility", 8, .enum(featureSetVisibilityFeatureDefaultSymbolVisibility)),
            Field("enforce_proto_limits", 9, .enum(featureSetProtoLimitsFeatureEnforceProtoLimits)),
        ],
        extensionRanges: [1_000...9_994, 9_995...9_999, 10_000...10_000]
    )

    static let featureSetVisibilityFeature = Message(
        name: "google.protobuf.FeatureSet.VisibilityFeature",
        fields: []
    )

    static let featureSetProtoLimitsFeature = Message(
        name: "google.protobuf.FeatureSet.ProtoLimitsFeature",
        fields: []
    )

    static let featureSetDefaults = Message(
        name: "google.protobuf.FeatureSetDefaults",
        fields: [
            Field("defaults", 1, .message("google.protobuf.FeatureSetDefaults.FeatureSetEditionDefault"), .repeated(.expanded)),
            Field("minimum_edition", 4, .enum(edition)),
            Field("maximum_edition", 5, .enum(edition)),
        ]
    )

    static let featureSetDefaultsFeatureSetEditionDefault = Message(
        name: "google.protobuf.FeatureSetDefaults.FeatureSetEditionDefault",
        fields: [
            Field("edition", 3, .enum(edition)),
            Field("overridable_features", 4, .message("google.protobuf.FeatureSet")),
            Field("fixed_features", 5, .message("google.protobuf.FeatureSet")),
        ],
        reservedNames: ["features"]
    )

    static let sourceCodeInfo = Message(
        name: "google.protobuf.SourceCodeInfo",
        fields: [
            Field("location", 1, .message("google.protobuf.SourceCodeInfo.Location"), .repeated(.expanded))
        ],
        extensionRanges: [536_000_000...536_000_000]
    )

    static let sourceCodeInfoLocation = Message(
        name: "google.protobuf.SourceCodeInfo.Location",
        fields: [
            Field("path", 1, .int32, .repeated(.packed)),
            Field("span", 2, .int32, .repeated(.packed)),
            Field("leading_comments", 3, .string(.none)),
            Field("trailing_comments", 4, .string(.none)),
            Field("leading_detached_comments", 6, .string(.none), .repeated(.expanded)),
        ]
    )

    static let generatedCodeInfo = Message(
        name: "google.protobuf.GeneratedCodeInfo",
        fields: [
            Field("annotation", 1, .message("google.protobuf.GeneratedCodeInfo.Annotation"), .repeated(.expanded))
        ]
    )

    static let generatedCodeInfoAnnotation = Message(
        name: "google.protobuf.GeneratedCodeInfo.Annotation",
        fields: [
            Field("path", 1, .int32, .repeated(.packed)),
            Field("source_file", 2, .string(.none)),
            Field("begin", 3, .int32),
            Field("end", 4, .int32),
            Field("semantic", 5, .enum(generatedCodeInfoAnnotationSemantic)),
        ]
    )
}
