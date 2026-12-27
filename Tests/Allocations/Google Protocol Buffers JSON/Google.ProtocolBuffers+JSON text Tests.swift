#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Google_Protocol_Buffers_JSON
    import Testing

    extension Allocations {
        @Test
        func `the JSON text of the well-known types by hand`() throws {
            let duration = try #require(Google.ProtocolBuffers.Duration(seconds: 1, nanoseconds: 5))
            let timestamp = try #require(Google.ProtocolBuffers.Timestamp(seconds: 1, nanoseconds: 5))
            let paths = ["displayName", "labels"]
            Self.record("Google.ProtocolBuffers.Duration.jsonText", expected: 0) { Benchmark.consume(duration.jsonText) }
            Self.record("Google.ProtocolBuffers.Timestamp.jsonText", expected: 1) { Benchmark.consume(timestamp.jsonText) }
            Self.record("Google.ProtocolBuffers.FieldMask.init(jsonPaths:)", expected: 6) {
                Benchmark.consume(Google.ProtocolBuffers.FieldMask(jsonPaths: paths))
            }
        }
    }
#endif
