internal import Byte
internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.TextFormat.Writer {

    mutating func expand(_ message: Google.ProtocolBuffers.Message) throws(Google.ProtocolBuffers.Error) -> Bool {
        guard let schema, message.unknown.isEmpty, let packed = Self.packed(message), let type = packed.typeName else { return false }
        let resource = packed.resourceName
        guard
            resource.utf8.first != UInt8(ascii: "/"),
            resource.utf8.allSatisfy(Google.ProtocolBuffers.TextFormat.Scanner.isName),
            Google.ProtocolBuffers.TextFormat.Scanner.isTypeName(type),
            let content = Self.unpacked(packed, in: schema, limits: limits)
        else { return false }
        try block("[\(resource)]") { writer throws(Google.ProtocolBuffers.Error) in try writer.write(content) }
        return true
    }

    private static func packed(_ message: Google.ProtocolBuffers.Message) -> Google.ProtocolBuffers.`Any`? {
        guard message.type.name == Google.ProtocolBuffers.`Any`.type.name else { return nil }
        do throws(Google.ProtocolBuffers.Error) {
            return try Google.ProtocolBuffers.`Any`(message)
        } catch {
            return nil
        }
    }

    private static func unpacked(
        _ packed: Google.ProtocolBuffers.`Any`,
        in schema: Google.ProtocolBuffers.Schema,
        limits: Google.ProtocolBuffers.Limits
    ) -> Google.ProtocolBuffers.Message? {
        do throws(Google.ProtocolBuffers.Error) {
            let message = try packed.unpacked(in: schema, limits: limits)
            return isKnown(message) ? message : nil
        } catch {
            return nil
        }
    }

    private static func isKnown(_ message: Google.ProtocolBuffers.Message) -> Bool {
        guard message.unknown.isEmpty else { return false }
        return message.contents.values.allSatisfy { content in
            switch content {
            case .singular(let value): value.message.map(isKnown) ?? true
            case .repeated(let values): values.allSatisfy { $0.message.map(isKnown) ?? true }
            case .map(let entries): entries.values.allSatisfy { $0.message.map(isKnown) ?? true }
            }
        }
    }
}
