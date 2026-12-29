#if JSON
    import Coder
    import Google_Protocol_Buffers_JSON
    import JSON
    import Testing

    @Suite struct `Google.ProtocolBuffers.Duration+JSON.Coded Tests` {

        @Test(arguments: ["3.5s", "-3.5s", "1.000000001s", "-0.5s"])
        func `a duration is read and keeps its text`(text: String) throws {
            let read = Coder.Text<Google.ProtocolBuffers.Duration>(text: text)
            #expect(read.text == text)
            let value = try #require(read.value)
            let made = try Coder.Text(value)
            #expect(Google.ProtocolBuffers.Duration(jsonText: made.text) == value)
        }

        @Test(arguments: ["soon", "3.5", "1.0000000001s", "315576000001s"])
        func `a duration that does not fit keeps its text without a value`(text: String) {
            let read = Coder.Text<Google.ProtocolBuffers.Duration>(text: text)
            #expect(read.text == text)
            #expect(read.value == nil)
        }
    }
#endif
