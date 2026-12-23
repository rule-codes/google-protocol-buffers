public import Google_Protocol_Buffers

extension Google.ProtocolBuffers.JSON {

    public struct Options: Sendable, Hashable {

        public var unknown: Unknown

        public var printsDefaults: Bool

        public var printsDeclaredNames: Bool

        public var printsEnumNumbers: Bool

        public var limits: Google.ProtocolBuffers.Limits

        public init(
            unknown: Unknown = .refuse,
            printsDefaults: Bool = false,
            printsDeclaredNames: Bool = false,
            printsEnumNumbers: Bool = false,
            limits: Google.ProtocolBuffers.Limits = Google.ProtocolBuffers.Limits()
        ) {
            self.unknown = unknown
            self.printsDefaults = printsDefaults
            self.printsDeclaredNames = printsDeclaredNames
            self.printsEnumNumbers = printsEnumNumbers
            self.limits = limits
        }
    }
}
