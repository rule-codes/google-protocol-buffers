#if JSON
    public import Coder
    public import Google_Protocol_Buffers
    public import JSON

    extension Google.ProtocolBuffers.Floating: JSON::JSON.Coded {

        @usableFromInline
        internal static func jsonValue(_ json: consuming JSON::JSON) throws(JSON::JSON.Error) -> Self {
            let json = copy json
            guard let text = json.value.string else { return Self(try Swift::Double.coder.parse(json: json)) }
            switch text {
            case "NaN": return Self(.nan)
            case "Infinity": return Self(.infinity)
            case "-Infinity": return Self(-.infinity)

            default:
                guard Google.ProtocolBuffers.JSON.Integer.isNumber(text), let value = Swift::Double(text), value.isFinite else {
                    throw .typeMismatch(expected: "google-double", got: "\"\(text)\"")
                }
                return Self(value)
            }
        }

        @usableFromInline
        internal static func jsonTree(_ floating: borrowing Self) throws(JSON::JSON.Error) -> JSON::JSON {
            let value = floating.value
            if let number = JSON::JSON.number(value) { return number }
            if value.isNaN { return .string("NaN") }
            return .string(value < 0 ? "-Infinity" : "Infinity")
        }

        @inlinable
        public static var coder: Map<JSON::JSON, Self, JSON::JSON.Error>.Coder<JSON::JSON.Tree> {
            Map.Coder(upstream: JSON::JSON.Tree(), forward: jsonValue, backward: jsonTree)
        }
    }
#endif
