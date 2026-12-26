#if JSON
    public import Coder
    public import Google_Protocol_Buffers
    public import JSON

    extension Google.ProtocolBuffers.FieldMask: JSON::JSON.Coded {

        @usableFromInline
        internal static func jsonValue(_ text: consuming Swift::String) throws(JSON::JSON.Error) -> Self {
            let text = copy text
            guard let value = Self(jsonText: text) else {
                throw .typeMismatch(expected: "google-fieldmask", got: "\"\(text)\"")
            }
            return value
        }

        @usableFromInline
        internal static func jsonText(_ value: borrowing Self) throws(JSON::JSON.Error) -> Swift::String {
            guard let text = value.jsonText else {
                throw .typeMismatch(expected: "google-fieldmask", got: "\(value.paths)")
            }
            return text
        }

        @inlinable
        public static var coder: Map<Swift::String, Self, JSON::JSON.Error>.Coder<JSON::JSON.String> {
            Map.Coder(upstream: JSON::JSON.String(), forward: jsonValue, backward: jsonText)
        }
    }
#endif
