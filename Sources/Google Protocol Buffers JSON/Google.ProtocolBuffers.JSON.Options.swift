public import Google_Protocol_Buffers
internal import Product_Macro

extension Google.ProtocolBuffers.JSON {

    @Memberwise
    public struct Options: Sendable, Hashable {

        public var unknown: Unknown = .refuse

        public var printsDefaults: Bool = false

        public var printsDeclaredNames: Bool = false

        public var printsEnumNumbers: Bool = false

        public var limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
    }
}
