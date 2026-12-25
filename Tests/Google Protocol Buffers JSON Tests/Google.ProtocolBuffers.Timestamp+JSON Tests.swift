import Google_Protocol_Buffers_JSON
import Testing

@Suite
struct `Google.ProtocolBuffers.Timestamp+JSON Tests` {}

extension `Google.ProtocolBuffers.Timestamp+JSON Tests` {
    @Test(
        arguments: [
            (0, 0, "1970-01-01T00:00:00Z"),
            (-62_135_596_800, 0, "0001-01-01T00:00:00Z"),
            (253_402_300_799, 999_999_999, "9999-12-31T23:59:59.999999999Z"),
            (951_782_400, 10_000_000, "2000-02-29T00:00:00.010Z"),
            (-1, 1000, "1969-12-31T23:59:59.000001Z"),
        ] as [(Int64, Int32, String)]
    )
    func `a timestamp and its string`(seconds: Int64, nanoseconds: Int32, text: String) {
        let timestamp = Google.ProtocolBuffers.Timestamp(seconds: seconds, nanoseconds: nanoseconds)
        #expect(timestamp?.jsonString == text)
        #expect(Google.ProtocolBuffers.Timestamp(jsonString: text) == timestamp)
    }

    @Test
    func `an offset is read`() {
        #expect(Google.ProtocolBuffers.Timestamp(jsonString: "1970-01-01T01:30:00+01:30")?.seconds == 0)
        #expect(Google.ProtocolBuffers.Timestamp(jsonString: "1969-12-31T23:00:00-01:00")?.seconds == 0)
    }

    @Test(arguments: [
        "", "1970-01-01", "1970-01-01T00:00:00", "1970-01-01t00:00:00z", "1970-02-29T00:00:00Z", "1970-01-01T24:00:00Z",
        "1970-01-01T00:00:60Z", "1970-01-01T00:00:00.Z", "1970-01-01T00:00:00.0000000001Z", "0000-12-31T23:59:59Z",
        "0001-01-01T00:00:00+00:01", "1970-01-01T00:00:00+24:00", "1970-01-01T00:00:00Z ",
        "0000-12-31T23:59:59-23:59",
    ])
    func `text that is no timestamp is refused`(text: String) {
        #expect(Google.ProtocolBuffers.Timestamp(jsonString: text) == nil)
    }
}
