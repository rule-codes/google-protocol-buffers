public import Google

extension Google.ProtocolBuffers.Features {

    public enum DefaultSymbolVisibility: Int32, Sendable, Hashable, CaseIterable {

        case exportAll = 1

        case exportTopLevel = 2

        case localAll = 3

        case strict = 4
    }
}
