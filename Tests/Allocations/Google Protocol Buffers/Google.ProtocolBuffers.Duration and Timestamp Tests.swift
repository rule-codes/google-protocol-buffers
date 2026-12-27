#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Google_Protocol_Buffers
    import Testing

    extension Allocations {
        @Test
        func `a Duration by hand`() throws {
            let swift = Swift.Duration.milliseconds(-1500)
            let short = try #require(Google.ProtocolBuffers.Duration(seconds: 1))
            let long = try #require(Google.ProtocolBuffers.Duration(seconds: 1, nanoseconds: 5))
            Self.record("Google.ProtocolBuffers.Duration.init(_: Swift.Duration)", expected: 0) {
                Benchmark.consume(Google.ProtocolBuffers.Duration(swift))
            }
            Self.record("Google.ProtocolBuffers.Duration.duration", expected: 0) { Benchmark.consume(long.duration) }
            Self.record("Google.ProtocolBuffers.Duration.<(_:_:)", expected: 0) { Benchmark.consume(short < long) }
            Self.record("Google.ProtocolBuffers.Duration.message", expected: 2) { Benchmark.consume(long.message) }
        }

        @Test
        func `a Timestamp by hand`() throws {
            let early = try #require(Google.ProtocolBuffers.Timestamp(seconds: 1))
            let late = try #require(Google.ProtocolBuffers.Timestamp(seconds: 1, nanoseconds: 5))
            Self.record("Google.ProtocolBuffers.Timestamp.<(_:_:)", expected: 0) { Benchmark.consume(early < late) }
            Self.record("Google.ProtocolBuffers.Timestamp.message", expected: 2) { Benchmark.consume(late.message) }
        }
    }
#endif
