import Google_Protocol_Buffers_JSON
import Testing

@Suite
struct `Google.ProtocolBuffers.Duration+JSON Tests` {}

extension `Google.ProtocolBuffers.Duration+JSON Tests` {
    @Test(
        arguments: [
            (0, 0, "0s"), (3, 0, "3s"), (3, 1, "3.000000001s"), (3, 1000, "3.000001s"), (0, -500_000_000, "-0.500s"),
            (-315_576_000_000, -999_999_999, "-315576000000.999999999s"),
        ] as [(Int64, Int32, String)]
    )
    func `a duration and its string`(seconds: Int64, nanoseconds: Int32, text: String) {
        let duration = Google.ProtocolBuffers.Duration(seconds: seconds, nanoseconds: nanoseconds)
        #expect(duration?.jsonString == text)
        #expect(Google.ProtocolBuffers.Duration(jsonString: text) == duration)
    }

    @Test(arguments: ["", "s", "1", "1.s", ".5s", "+1s", "--1s", "1.0000000001s", "315576000001s", "1s ", "1.5.5s"])
    func `text that is no duration is refused`(text: String) {
        #expect(Google.ProtocolBuffers.Duration(jsonString: text) == nil)
    }
}
