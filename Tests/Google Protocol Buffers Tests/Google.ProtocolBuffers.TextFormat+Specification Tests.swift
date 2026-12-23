import Google_Protocol_Buffers
import Google_Protocol_Buffers_Text_Format
import Testing

extension `Google.ProtocolBuffers.TextFormat Tests` {
    static func specification() throws -> Schema {
        try Schema(
            messages: [
                Schema.Message(
                    name: "S",
                    fields: [
                        Field("value", 1, .double),
                        Field("foo", 2, .int32),
                        Field("bar", 3, .int32),
                        Field("quote", 4, .string),
                        Field("a_string", 5, .string),
                        Field("no_whitespace", 6, .string),
                        Field("reg_scalar", 7, .int32),
                        Field("reg_message", 8, .message("Foo")),
                        Field("any_value", 9, .message("google.protobuf.Any")),
                        Field("scalar", 10, .int32),
                        Field("scalars", 11, .int32, .repeated(.packed)),
                        Field("message", 12, .message("Foo")),
                        Field("messages", 13, .message("Foo"), .repeated(.expanded)),
                        Field("repeated_field", 14, .int32, .repeated(.packed)),
                        Field("local_field", 15, .int32),
                        Field("mygroup", 16, .message("MyGroup", .delimited)),
                        Field("grouplike", 17, .message("Parent.GroupLike", .delimited)),
                        Field("my_map", 18, .int32, .map(key: .string)),
                        Field("oneofs", 19, .message("MessageWithOneof"), .repeated(.expanded)),
                    ],
                    extensionRanges: [100...200]
                ),
                Schema.Message(name: "Foo", fields: [Field("foo", 1, .string)]),
                Schema.Message(name: "MyGroup", fields: [Field("my_value", 1, .int32)]),
                Schema.Message(name: "Parent.GroupLike", fields: [Field("foo", 1, .int32)]),
                Schema.Message(
                    name: "MessageWithOneof",
                    fields: [
                        Field("not_part_of_oneof", 1, .string),
                        Field("first_oneof_field", 2, .string, oneof: "Example"),
                        Field("second_oneof_field", 3, .string, oneof: "Example"),
                    ]
                ),
                Schema.Message(name: "com.foo.any", fields: [Field("foo", 1, .string)]),
                Schema.Message(name: "com.example.SomeType", fields: [Field("field1", 1, .string)]),
                Google.ProtocolBuffers.`Any`.type,
            ],
            extensions: [
                .init(of: "S", Field("com.foo.ext", 100, .int32)),
                .init(of: "S", Field("com.foo.ext.scalar", 101, .int32)),
                .init(of: "S", Field("com.foo.ext.message", 102, .message("Foo"))),
                .init(of: "S", Field("com.example.ext_field", 103, .int32)),
            ]
        )
    }

    static func example(_ text: String) throws -> String {
        let schema = try specification()
        return try Message(text: text, as: "S", in: schema).text(in: schema, layout: .line)
    }

    static let example0: (String, String) = ("value: -2.0", "value: -2.0")

    static let example1: (String, String) = ("value: - 2.0", "value: -2.0")

    static let example2: (String, String) = ("value: -\n  # comment\n  2.0", "value: -2.0")

    static let example3: (String, String) = ("foo: 10 bar: 20", "foo: 10 bar: 20")

    static let example4: (String, String) = ("foo: 10,bar: 20", "foo: 10 bar: 20")

    static let example5: (String, String) = ("foo: 10[com.foo.ext]: 20", "foo: 10 [com.foo.ext]: 20")

    static let example6: (String, String) = ("value: 10", "value: 10.0")

    static let example7: (String, String) = ("value: 10f", "value: 10.0")

    static let example8: (String, String) = ("value: 1.0f", "value: 1.0")

    static let example9: (String, String) = (
        """
        quote:
            "When we got into office, the thing that surprised me most was to find "
            "that things were just as bad as we'd been saying they were.\\n\\n"
            "  -- John F. Kennedy"
        """,
        #"quote: "When we got into office, the thing that surprised me most was to find "#
            + #"that things were just as bad as we'd been saying they were.\n\n  -- John F. Kennedy""#
    )

    static let example10: (String, String) = (
        "a_string: \"first part\" 'second part'\n          \"third part\"\nno_whitespace: \"first\"\"second\"'third''fourth'",
        #"a_string: "first partsecond partthird part" no_whitespace: "firstsecondthirdfourth""#
    )

    static let example11: (String, String) = (
        """
        reg_scalar: 10
        reg_message { foo: "bar" }

        [com.foo.ext.scalar]: 10
        [com.foo.ext.message] { foo: "bar" }

        any_value {
          [type.googleapis.com/com.foo.any] { foo: "bar" }
        }
        """,
        #"reg_scalar: 10 reg_message { foo: "bar" } any_value { [type.googleapis.com/com.foo.any] { foo: "bar" } } "#
            + #"[com.foo.ext.scalar]: 10 [com.foo.ext.message] { foo: "bar" }"#
    )

    static let example12: (String, String) = ("scalar: 10", "scalar: 10")

    static let example13: (String, String) = ("scalars: [1, 2, 3]", "scalars: 1 scalars: 2 scalars: 3")

    static let example14: (String, String) = ("message: {}", "message { }")

    static let example15: (String, String) = ("message  {}", "message { }")

    static let example16: (String, String) = ("messages: [{}, {}]", "messages { } messages { }")

    static let example17: (String, String) = ("messages  [{}, {}]", "messages { } messages { }")

    static let example18: (String, String) = (#"message: { foo: "bar" }"#, #"message { foo: "bar" }"#)

    static let example19: (String, String) = (#"message: < foo: "bar" >"#, #"message { foo: "bar" }"#)

    static let example20: (String, String) = ("local_field: 10\n[com.example.ext_field]: 20", "local_field: 10 [com.example.ext_field]: 20")

    static let example21: (String, String) = (
        #"""
        local_field: 10

        # An Any value using regular fields.
        any_value {
          type_url: "type.googleapis.com/com.example.SomeType"
          value: "\x0a\x05hello"  # serialized bytes of com.example.SomeType
        }
        """#,
        #"any_value { [type.googleapis.com/com.example.SomeType] { field1: "hello" } } local_field: 10"#
    )

    static let example22: (String, String) = (
        "MyGroup {\n  my_value: 1\n}",
        "MyGroup { my_value: 1 }"
    )

    static let example23: (String, String) = ("GroupLike {\n  foo: 2;\n}", "GroupLike { foo: 2 }")

    static let example24: (String, String) = (
        """
        my_map { key: "entry1" value: 1 }
        my_map { key: "entry2" value: 2 }

        # You can also use the list syntax
        my_map: [
          { key: "entry3" value: 3 },
          { key: "entry4" value: 4 }
        ]
        """,
        (1...4).map { "my_map { key: \"entry\($0)\" value: \($0) }" }.joined(separator: " ")
    )

    static let example25: (String, String) = (
        """
        oneofs {
          not_part_of_oneof: "always valid"
          first_oneof_field: "valid by itself"
        }
        oneofs {
          not_part_of_oneof: "always valid"
          second_oneof_field: "valid by itself"
        }
        """,
        #"oneofs { not_part_of_oneof: "always valid" first_oneof_field: "valid by itself" } "#
            + #"oneofs { not_part_of_oneof: "always valid" second_oneof_field: "valid by itself" }"#
    )

    static let examples: [(String, String)] = [
        example0,
        example1,
        example2,
        example3,
        example4,
        example5,
        example6,
        example7,
        example8,
        example9,
        example10,
        example11,
        example12,
        example13,
        example14,
        example15,
        example16,
        example17,
        example18,
        example19,
        example20,
        example21,
        example22,
        example23,
        example24,
        example25,
    ]

    @Test(arguments: examples)
    func `the specification's valid examples`(text: String, written: String) throws {
        #expect(try Self.example(text) == written)
    }

    @Test(arguments: [
        "value: 2 . 0",
        "foo: 10bar: 20",
        "scalar  10",
        "scalars  [1, 2, 3]",
        "scalar: [0]",
        "oneofs {\n  not_part_of_oneof: \"always valid\"\n  first_oneof_field: \"not valid\"\n  second_oneof_field: \"not valid\"\n}",
    ])
    func `the specification's invalid examples`(text: String) {
        #expect(throws: Google.ProtocolBuffers.TextFormat.Error.self) { try Self.example(text) }
    }
}
