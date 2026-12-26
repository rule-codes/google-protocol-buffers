#if Form
    public import Coder
    public import Form
    public import Google_Protocol_Buffers
    internal import Google_Protocol_Buffers_JSON

    extension Google.ProtocolBuffers.FieldMask: Form.Coded {

        @usableFromInline
        internal static func formValue(_ text: consuming Swift::String) throws(Form.Error) -> Self {
            let text = copy text
            guard let value = Self(jsonText: text) else {
                throw .invalid(path: [], value: text, expected: "google-fieldmask")
            }
            return value
        }

        @usableFromInline
        internal static func formText(_ value: borrowing Self) throws(Form.Error) -> Swift::String {
            guard let text = value.jsonText else {
                throw .invalid(path: [], value: "\(value.paths)", expected: "google-fieldmask")
            }
            return text
        }

        @inlinable
        public static var fields: Map<Swift::String, Self, Form.Error>.Coder<Form.Scalar<Swift::String>> {
            Form.Scalar<Swift::String>().map(to: formValue, from: formText)
        }
    }
#endif
