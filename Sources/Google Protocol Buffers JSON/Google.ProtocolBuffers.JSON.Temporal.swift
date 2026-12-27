internal import ASCII
internal import Calendar
internal import Calendar_Gregorian
internal import Cardinal
internal import Google_Protocol_Buffers
internal import IETF_RFC_3339
internal import Time

extension Google.ProtocolBuffers.JSON {

    enum Temporal {}
}

extension Google.ProtocolBuffers.JSON.Temporal {

    static func fraction(_ nanoseconds: Int32) -> (digits: UInt8, text: String) {
        let magnitude = Int(nanoseconds.magnitude)
        guard magnitude != 0 else { return (0, "") }
        let digits: UInt8 = magnitude % 1_000_000 == 0 ? 3 : magnitude % 1000 == 0 ? 6 : 9
        let padded = String(1_000_000_000 + magnitude).dropFirst()
        return (digits, "." + padded.prefix(Int(digits)))
    }

    static func timestamp(_ text: String) -> Google.ProtocolBuffers.Timestamp? {
        guard !text.utf8.contains(UInt8(ascii: "t")), !text.utf8.contains(UInt8(ascii: "z")) else { return nil }
        guard !text.utf8.starts(with: "0000".utf8) else { return nil }
        if let dot = text.utf8.firstIndex(of: UInt8(ascii: ".")) {
            let digits = text.utf8[text.utf8.index(after: dot)...].prefix(while: ASCII.Classification.isDigit)
            guard digits.count <= 9 else { return nil }
        }
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            let instant = Time.Instant(try IETF.RFC.`3339`.DateTime(text))
            return Google.ProtocolBuffers.Timestamp(seconds: instant.seconds, nanoseconds: instant.nanoseconds)
        } catch {
            return nil
        }
    }

    static func text(_ timestamp: Google.ProtocolBuffers.Timestamp) -> String? {
        do {
            return try IETF.RFC.`3339`.DateTime(
                Time.Instant(secondsSinceUnixEpoch: timestamp.seconds, nanosecondFraction: timestamp.nanoseconds),
                precision: Cardinal(UInt(fraction(timestamp.nanoseconds).digits))
            ).description
        } catch {
            return nil
        }
    }

    static func duration(_ text: String) -> Google.ProtocolBuffers.Duration? {
        guard text.utf8.last == UInt8(ascii: "s") else { return nil }
        var body = text.dropLast()
        let isNegative = body.utf8.first == UInt8(ascii: "-")
        if isNegative { body = body.dropFirst() }
        let parts = body.split(separator: ".", omittingEmptySubsequences: false)
        func isDigits(_ part: Substring) -> Bool {
            !part.isEmpty && part.utf8.allSatisfy(ASCII.Classification.isDigit)
        }
        guard parts.count <= 2, parts.allSatisfy(isDigits), let seconds = parts.first.flatMap({ Int64($0) }) else { return nil }
        var nanoseconds: Int32 = 0
        if parts.count == 2 {
            let digits = parts[1]
            guard digits.utf8.count <= 9,
                let value = Int32(digits + String(repeating: "0", count: 9 - digits.utf8.count))
            else { return nil }
            nanoseconds = value
        }
        return Google.ProtocolBuffers.Duration(
            seconds: isNegative ? 0 &- seconds : seconds,
            nanoseconds: isNegative ? 0 &- nanoseconds : nanoseconds
        )
    }

    static func text(_ duration: Google.ProtocolBuffers.Duration) -> String {
        let sign = duration.seconds < 0 || duration.nanoseconds < 0 ? "-" : ""
        return "\(sign)\(duration.seconds.magnitude)\(fraction(duration.nanoseconds).text)s"
    }
}
