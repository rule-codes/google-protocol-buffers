internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.JSON {

    struct Integer {

        let isNegative: Bool

        let magnitude: UInt64
    }
}

extension Google.ProtocolBuffers.JSON.Integer {

    static func isNumber(_ text: String) -> Bool {
        var rest = Substring(text).utf8[...]
        func digits() -> Int {
            var count = 0
            while let unit = rest.first, UInt8(ascii: "0")...UInt8(ascii: "9") ~= unit {
                rest.removeFirst()
                count += 1
            }
            return count
        }
        if rest.first == UInt8(ascii: "-") { rest.removeFirst() }
        let leadsWithZero = rest.first == UInt8(ascii: "0")
        let whole = digits()
        guard whole > 0, whole == 1 || !leadsWithZero else { return false }
        if rest.first == UInt8(ascii: ".") {
            rest.removeFirst()
            guard digits() > 0 else { return false }
        }
        if rest.first == UInt8(ascii: "e") || rest.first == UInt8(ascii: "E") {
            rest.removeFirst()
            if rest.first == UInt8(ascii: "+") || rest.first == UInt8(ascii: "-") { rest.removeFirst() }
            guard digits() > 0 else { return false }
        }
        return rest.isEmpty
    }

    init(_ text: String) throws(Google.ProtocolBuffers.JSON.Error.Reason) {
        guard Self.isNumber(text) else { throw .number }
        let parts = text.split(maxSplits: 1, omittingEmptySubsequences: false) { $0 == "e" || $0 == "E" }
        let mantissa = parts[0].drop { $0 == "-" }.split(separator: ".", omittingEmptySubsequences: false)
        var digits = Array(mantissa[0].utf8)
        var scale = 0
        if mantissa.count > 1 {
            digits += mantissa[1].utf8
            scale = -mantissa[1].utf8.count
        }
        while digits.last == UInt8(ascii: "0") {
            digits.removeLast()
            scale += 1
        }
        let significant = digits.drop { $0 == UInt8(ascii: "0") }
        guard !significant.isEmpty else {
            self.init(isNegative: false, magnitude: 0)
            return
        }
        var exponent = 0
        if parts.count > 1 {
            guard let written = Int(parts[1]), -1_000_000...1_000_000 ~= written else { throw .range }
            exponent = written
        }
        let zeros = scale + exponent
        guard zeros >= 0 else { throw .number }
        guard zeros <= 20 else { throw .range }
        var magnitude: UInt64 = 0
        for unit in Array(significant) + Array(repeating: UInt8(ascii: "0"), count: zeros) {
            let (scaled, scaledOverflow) = magnitude.multipliedReportingOverflow(by: 10)
            let (sum, sumOverflow) = scaled.addingReportingOverflow(UInt64(unit - UInt8(ascii: "0")))
            guard !scaledOverflow, !sumOverflow else { throw .range }
            magnitude = sum
        }
        self.init(isNegative: text.utf8.first == UInt8(ascii: "-"), magnitude: magnitude)
    }

    func value<Value: FixedWidthInteger>(as type: Value.Type = Value.self) throws(Google.ProtocolBuffers.JSON.Error.Reason) -> Value {
        guard isNegative else {
            guard let value = Value(exactly: magnitude) else { throw .range }
            return value
        }
        guard Value.isSigned, magnitude <= UInt64(Int64.max) + 1,
            let value = Value(exactly: Int64(bitPattern: 0 &- magnitude))
        else { throw .range }
        return value
    }
}
