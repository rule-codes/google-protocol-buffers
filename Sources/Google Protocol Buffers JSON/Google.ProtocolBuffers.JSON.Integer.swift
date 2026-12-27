internal import ASCII
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.JSON {

    struct Integer {

        let isNegative: Bool

        let magnitude: UInt64
    }
}

extension Google.ProtocolBuffers.JSON.Integer {

    static func isNumber(_ text: String) -> Bool {
        var rest = Substring(text).utf8
        func digits() -> Int {
            var count = 0
            while let unit = rest.first, ASCII.Classification.isDigit(unit) {
                rest = rest.dropFirst()
                count += 1
            }
            return count
        }
        if rest.first == UInt8(ascii: "-") { rest = rest.dropFirst() }
        let leadsWithZero = rest.first == UInt8(ascii: "0")
        let whole = digits()
        guard whole > 0, whole == 1 || !leadsWithZero else { return false }
        if rest.first == UInt8(ascii: ".") {
            rest = rest.dropFirst()
            guard digits() > 0 else { return false }
        }
        if rest.first == UInt8(ascii: "e") || rest.first == UInt8(ascii: "E") {
            rest = rest.dropFirst()
            if rest.first == UInt8(ascii: "+") || rest.first == UInt8(ascii: "-") { rest = rest.dropFirst() }
            guard digits() > 0 else { return false }
        }
        return rest.isEmpty
    }

    init(_ text: String) throws(Google.ProtocolBuffers.JSON.Error.Reason) {
        guard Self.isNumber(text) else { throw .number }
        var digits: [UInt8] = []
        var decimals = 0
        var isFraction = false
        var rest = Substring(text).utf8
        while let unit = rest.first, unit | 0x20 != UInt8(ascii: "e") {
            rest = rest.dropFirst()
            if ASCII.Classification.isDigit(unit) {
                digits.append(unit)
                if isFraction { decimals += 1 }
            } else if unit == UInt8(ascii: ".") {
                isFraction = true
            }
        }
        var trailing = 0
        while digits.last == UInt8(ascii: "0") {
            _ = digits.popLast()
            trailing += 1
        }
        let significant = digits.drop { $0 == UInt8(ascii: "0") }
        guard !significant.isEmpty else {
            self.init(isNegative: false, magnitude: 0)
            return
        }
        var exponent = 0
        if !rest.isEmpty {
            guard let written = Int(Substring(rest.dropFirst())), -1_000_000...1_000_000 ~= written else { throw .range }
            exponent = written
        }
        let zeros = exponent &+ trailing &- decimals
        guard zeros >= 0 else { throw .number }
        guard zeros <= 19 else { throw .range }
        var magnitude: UInt64 = 0
        for unit in Array(significant) + Array(repeating: UInt8(ascii: "0"), count: zeros) {
            let (scaled, scaledOverflow) = magnitude.multipliedReportingOverflow(by: 10)
            let (sum, sumOverflow) = scaled.addingReportingOverflow(UInt64(unit & 0x0f))
            guard !scaledOverflow, !sumOverflow else { throw .range }
            magnitude = sum
        }
        self.init(isNegative: text.utf8.first == UInt8(ascii: "-"), magnitude: magnitude)
    }

    func value<Value: FixedWidthInteger>(as type: Value.Type = Value.self) throws(Google.ProtocolBuffers.JSON.Error.Reason) -> Value {
        guard let value = Value(isNegative: isNegative, magnitude: magnitude) else { throw .range }
        return value
    }
}
