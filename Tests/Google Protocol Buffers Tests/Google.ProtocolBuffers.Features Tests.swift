import Google_Protocol_Buffers
import Testing

@Suite
struct `Google.ProtocolBuffers.Features Tests` {}

extension `Google.ProtocolBuffers.Features Tests` {
    static func options(_ hex: String) throws -> Google.ProtocolBuffers.Message {
        try Google.ProtocolBuffers.Message(decoding: Fixture.bytes(hex), as: "google.protobuf.FeatureSet", in: .descriptor)
    }

    @Test
    func `each edition has its defaults`() {
        let proto2 = Google.ProtocolBuffers.Features(edition: .proto2)
        #expect(proto2.fieldPresence == .explicit)
        #expect(proto2.enumType == .closed)
        #expect(proto2.repeatedFieldEncoding == .expanded)
        #expect(proto2.utf8Validation == .none)
        #expect(proto2.jsonFormat == .legacyBestEffort)
        let proto3 = Google.ProtocolBuffers.Features(edition: .proto3)
        #expect(proto3.fieldPresence == .implicit)
        #expect(proto3.enumType == .open)
        #expect(proto3.repeatedFieldEncoding == .packed)
        #expect(proto3.utf8Validation == .verify)
        let edition2023 = Google.ProtocolBuffers.Features(edition: .edition2023)
        #expect(edition2023.fieldPresence == .explicit)
        #expect(edition2023.messageEncoding == .lengthPrefixed)
        #expect(edition2023.enforceNamingStyle == .styleLegacy)
        let edition2024 = Google.ProtocolBuffers.Features(edition: .edition2024)
        #expect(edition2024.enforceNamingStyle == .style2024)
        #expect(edition2024.defaultSymbolVisibility == .exportTopLevel)
        let edition2026 = Google.ProtocolBuffers.Features(edition: .edition2026)
        #expect(edition2026.enforceNamingStyle == .style2026)
        #expect(edition2026.defaultSymbolVisibility == .strict)
        #expect(edition2026.enforceProtoLimits == .protoLimits2026)
    }

    @Test
    func `a set overrides what it states`() throws {
        var features = Google.ProtocolBuffers.Features(edition: .edition2023)
        try features.override(with: try Self.options("08022802"))
        #expect(features.fieldPresence == .implicit)
        #expect(features.messageEncoding == .delimited)
        #expect(features.enumType == .open)
    }

    @Test
    func `an unknown feature is refused`() throws {
        var features = Google.ProtocolBuffers.Features(edition: .edition2023)
        let unknown = try Self.options("5001")
        #expect(throws: Google.ProtocolBuffers.Schema.Error.feature(number: 10)) { try features.override(with: unknown) }
    }

    @Test
    func `a set overrides each feature it states`() throws {
        var features = Google.ProtocolBuffers.Features(edition: .proto2)
        try features.override(with: try Self.options("0803" + "1001" + "1801" + "2002" + "2802" + "3001" + "3801" + "4001" + "4802"))
        var expected = Google.ProtocolBuffers.Features(edition: .proto2)
        expected.fieldPresence = .legacyRequired
        expected.enumType = .open
        expected.repeatedFieldEncoding = .packed
        expected.utf8Validation = .verify
        expected.messageEncoding = .delimited
        expected.jsonFormat = .allow
        expected.enforceNamingStyle = .style2024
        expected.defaultSymbolVisibility = .exportAll
        expected.enforceProtoLimits = .protoLimits2026
        #expect(features == expected)
        try features.override(with: try Self.options("4002"))
        #expect(features.defaultSymbolVisibility == .exportTopLevel)
    }

    @Test
    func `only a feature set overrides features`() throws {
        var features = Google.ProtocolBuffers.Features(edition: .proto3)
        let duration = try Google.ProtocolBuffers.Message("google.protobuf.Duration", in: .wellKnown)
        #expect(throws: Google.ProtocolBuffers.Schema.Error.unresolved(name: "google.protobuf.Duration")) { try features.override(with: duration) }
    }
}
