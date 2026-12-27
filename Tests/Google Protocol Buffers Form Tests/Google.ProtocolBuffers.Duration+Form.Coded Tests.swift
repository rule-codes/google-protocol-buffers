#if Form
    import Coder
    import Form
    import Google_Protocol_Buffers_Form
    import Testing

    @Suite struct `Google.ProtocolBuffers.Duration+Form.Coded Tests` {

        @Test
        func `a duration is read and written`() throws {
            let read = Coder.Text<Google.ProtocolBuffers.Duration>(text: "-3.5s")
            #expect(read.value == Google.ProtocolBuffers.Duration(seconds: -3, nanoseconds: -500_000_000))
            let value = try #require(read.value)
            #expect(try Coder.Text(value).text == "-3.500s")
        }

        @Test
        func `text that is no duration keeps its text without a value`() {
            let read = Coder.Text<Google.ProtocolBuffers.Duration>(text: "soon")
            #expect(read.text == "soon")
            #expect(read.value == nil)
        }
    }
#endif
