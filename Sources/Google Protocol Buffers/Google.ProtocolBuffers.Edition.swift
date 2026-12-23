public import Google

extension Google.ProtocolBuffers {

    public enum Edition: Int32, Sendable, Hashable, CaseIterable {

        case proto2 = 998

        case proto3 = 999

        case edition2023 = 1000

        case edition2024 = 1001

        case edition2026 = 1002
    }
}

extension Google.ProtocolBuffers.Edition: Comparable {

    public static func < (lhs: Self, rhs: Self) -> Bool { lhs.rawValue < rhs.rawValue }
}
