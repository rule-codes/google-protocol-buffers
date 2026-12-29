#if JSON
    import Coder
    import Google_Protocol_Buffers_JSON
    import JSON
    import Testing

    @Suite struct `Google.ProtocolBuffers.FieldMask+JSON.Coded Tests` {

        @Test
        func `a mask of two paths is read and written`() throws {
            let read = Coder.Text<Google.ProtocolBuffers.FieldMask>(text: "displayName,topic.labels")
            #expect(read.value?.jsonPaths == ["displayName", "topic.labels"])
            let made = try #require(Google.ProtocolBuffers.FieldMask(jsonPaths: ["displayName", "topic.labels"]))
            #expect(try Coder.Text(made).text == "displayName,topic.labels")
        }

        @Test
        func `a mask that does not fit keeps its text without a value`() {
            let read = Coder.Text<Google.ProtocolBuffers.FieldMask>(text: "display_name")
            #expect(read.text == "display_name")
            #expect(read.value == nil)
        }

        @Test
        func `a mask that camel case cannot say is not written`() {
            #expect(throws: JSON.Error.self) { try Google.ProtocolBuffers.FieldMask.coder.serialize(Google.ProtocolBuffers.FieldMask(["fooBar"])) }
        }
    }
#endif
