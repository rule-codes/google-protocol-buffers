#if Form
    import Coder
    import Form
    import Google_Protocol_Buffers_Form
    import Testing

    @Suite struct `Google.ProtocolBuffers.FieldMask+Form.Coded Tests` {

        @Test
        func `a mask of two paths is read and written`() throws {
            let made = try #require(Google.ProtocolBuffers.FieldMask(jsonPaths: ["displayName", "labels"]))
            #expect(try Coder.Text(made).text == "displayName,labels")
            #expect(Coder.Text<Google.ProtocolBuffers.FieldMask>(text: "displayName,labels").value == made)
        }

        @Test
        func `text that is no mask has no value, and a mask that camel case cannot say has no text`() {
            #expect(Coder.Text<Google.ProtocolBuffers.FieldMask>(text: "display_name").value == nil)
            #expect(throws: Form.Error.self) { try Coder.Text(Google.ProtocolBuffers.FieldMask(["fooBar"])).text }
        }
    }
#endif
