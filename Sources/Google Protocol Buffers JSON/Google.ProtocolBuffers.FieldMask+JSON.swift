public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.FieldMask {

    public init?(jsonPaths: some Swift.Sequence<some StringProtocol>) {
        var paths: [String] = []
        for path in jsonPaths {
            guard !path.utf8.contains(UInt8(ascii: ",")), let snake = Google.ProtocolBuffers.JSON.Name.snake(path) else {
                return nil
            }
            paths.append(snake)
        }
        self.init(paths)
    }

    public init?(jsonText: String) {
        self.init(jsonPaths: jsonText.split(separator: ","))
    }

    public var jsonPaths: [String]? {
        var result: [String] = []
        for declared in paths {
            let segments = declared.split(separator: ".", omittingEmptySubsequences: false).map { segment in
                let name = String(segment)
                let camel = Google.ProtocolBuffers.Schema.Field.jsonName(for: name)
                return Google.ProtocolBuffers.JSON.Name.snake(camel) == name ? camel : ""
            }
            guard !segments.contains(""), !declared.utf8.contains(UInt8(ascii: ",")) else { return nil }
            result.append(segments.joined(separator: "."))
        }
        return result
    }

    public var jsonText: String? { jsonPaths?.joined(separator: ",") }
}
