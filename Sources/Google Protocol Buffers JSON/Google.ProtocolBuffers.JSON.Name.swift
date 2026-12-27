internal import ASCII
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.JSON {

    enum Name {}
}

extension Google.ProtocolBuffers.JSON.Name {

    static func snake(_ name: some StringProtocol) -> String? {
        var result: [UInt8] = []
        result.reserveCapacity(name.utf8.count)
        for unit in name.utf8 {
            if unit == UInt8(ascii: "_") { return nil }
            if ASCII.Classification.isUppercase(unit) {
                result.append(UInt8(ascii: "_"))
                result.append(unit | 0x20)
            } else {
                result.append(unit)
            }
        }
        return String(decoding: result, as: UTF8.self)
    }

    static func key(_ field: Google.ProtocolBuffers.Schema.Field, isExtension: Bool) -> String {
        isExtension ? "[\(field.name)]" : field.jsonName
    }
}
