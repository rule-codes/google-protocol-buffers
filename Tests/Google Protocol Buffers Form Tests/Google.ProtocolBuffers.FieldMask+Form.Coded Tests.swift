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
    }
#endif
