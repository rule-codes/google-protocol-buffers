import Google_Protocol_Buffers
import Testing

@Suite
struct `Google.ProtocolBuffers.FieldNumber Tests` {}

extension `Google.ProtocolBuffers.FieldNumber Tests` {
    @Test
    func `a field number is 1 to 536870911`() {
        #expect(Google.ProtocolBuffers.FieldNumber(exactly: 0) == nil)
        #expect(Google.ProtocolBuffers.FieldNumber(exactly: 1)?.value == 1)
        #expect(Google.ProtocolBuffers.FieldNumber(exactly: 536_870_911) == .maximum)
        #expect(Google.ProtocolBuffers.FieldNumber(exactly: 536_870_912) == nil)
        #expect(Google.ProtocolBuffers.FieldNumber(integerLiteral: 1).value == 1)
        #expect(Google.ProtocolBuffers.FieldNumber(integerLiteral: 536_870_911) == .maximum)
    }

    @Test
    func `a literal outside 1 to 536870911 stops the program`() async {
        await #expect(processExitsWith: .failure) {
            _ = Google.ProtocolBuffers.FieldNumber(integerLiteral: 0)
        }
        await #expect(processExitsWith: .failure) {
            _ = Google.ProtocolBuffers.FieldNumber(integerLiteral: 536_870_912)
        }
    }
}
