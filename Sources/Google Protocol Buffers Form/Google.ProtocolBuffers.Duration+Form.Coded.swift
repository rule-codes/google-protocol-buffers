#if Form
    public import Coder
    public import Form
    public import Google_Protocol_Buffers
    internal import Google_Protocol_Buffers_JSON

    extension Google.ProtocolBuffers.Duration: Form.Coded {

        @usableFromInline
        internal static func formValue(_ text: consuming Swift::String) throws(Form.Error) -> Self {
            let text = copy text
            guard let value = Self(jsonText: text) else {
                throw .invalid(path: [], value: text, expected: "google-duration")
            }
            return value
        }

        @usableFromInline
        internal static func formText(_ value: borrowing Self) throws(Form.Error) -> Swift::String {
            value.jsonText
        }

        @inlinable
        public static var fields: Map<Swift::String, Self, Form.Error>.Coder<Form.Scalar<Swift::String>> {
            Form.Scalar<Swift::String>().map(to: formValue, from: formText)
        }
    }
#endif
