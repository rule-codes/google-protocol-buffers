#if JSON
    import Google_Protocol_Buffers_JSON
    import JSON
    import Testing

    @Suite struct `Google.ProtocolBuffers.Floating+JSON.Coded Tests` {

        @Test(arguments: [
            (#""Infinity""#, Double.infinity), (#""-Infinity""#, -Double.infinity),
            ("1.5", 1.5), (#""1.5""#, 1.5), ("-2", -2),
        ])
        func `a number or its text is read`(text: String, value: Double) throws {
            #expect(try Google.ProtocolBuffers.Floating(jsonString: text).value == value)
        }

        @Test
        func `a value that is not finite is written as its word`() throws {
            let read = try Google.ProtocolBuffers.Floating(jsonString: #""NaN""#)
            #expect(read.value.isNaN)
            #expect(read == Google.ProtocolBuffers.Floating(.nan))
            #expect(try Google.ProtocolBuffers.Floating.coder.json(read) == .string("NaN"))
            #expect(try Google.ProtocolBuffers.Floating.coder.json(.init(-.infinity)) == .string("-Infinity"))
        }

        @Test(arguments: [#""many""#, #""inf""#, "true"])
        func `another value is refused`(text: String) {
            #expect(throws: JSON.Error.self) { try Google.ProtocolBuffers.Floating(jsonString: text) }
        }
    }
#endif
