internal import Google_Protocol_Buffers
internal import IETF_RFC_8259

extension Google.ProtocolBuffers.JSON.Reader {

    func read(
        _ special: Google.ProtocolBuffers.JSON.Special,
        _ json: IETF.RFC.`8259`.Value,
        into message: inout Google.ProtocolBuffers.Message,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) {
        switch special {
        case .any:
            try any(try object(json, path: path), into: &message, path: path, depth: depth)

        case .timestamp:
            guard let time = Google.ProtocolBuffers.JSON.Temporal.timestamp(try string(json, path: path)) else {
                throw Google.ProtocolBuffers.JSON.Error(.format, at: path)
            }
            try put(.singular(.int64(time.seconds)), 1, into: &message, path: path)
            try put(.singular(.int32(time.nanoseconds)), 2, into: &message, path: path)

        case .duration:
            guard let duration = Google.ProtocolBuffers.JSON.Temporal.duration(try string(json, path: path)) else {
                throw Google.ProtocolBuffers.JSON.Error(.format, at: path)
            }
            try put(.singular(.int64(duration.seconds)), 1, into: &message, path: path)
            try put(.singular(.int32(duration.nanoseconds)), 2, into: &message, path: path)

        case .fieldMask:
            guard let mask = Google.ProtocolBuffers.FieldMask(jsonText: try string(json, path: path)) else {
                throw Google.ProtocolBuffers.JSON.Error(.format, at: path)
            }
            try put(.repeated(mask.paths.map { .string($0) }), 1, into: &message, path: path)

        case .structure:
            var entries: [Google.ProtocolBuffers.Message.MapKey: Google.ProtocolBuffers.Message.Value] = [:]
            for (name, item) in try object(json, path: path) {
                entries[.string(name)] = .message(try nested(item, path: path + [.key(name)], depth: depth))
            }
            try put(.map(entries), 1, into: &message, path: path)

        case .list:
            var values: [Google.ProtocolBuffers.Message.Value] = []
            for (index, item) in try array(json, path: path).enumerated() {
                values.append(.message(try nested(item, path: path + [.index(index)], depth: depth)))
            }
            try put(.repeated(values), 1, into: &message, path: path)

        case .value:
            try dynamic(json, into: &message, path: path, depth: depth)

        case .wrapper(let kind):
            try put(.singular(try scalar(json, kind, path: path)), 1, into: &message, path: path)
        }
    }

    private func nested(_ json: IETF.RFC.`8259`.Value, path: [Google.ProtocolBuffers.JSON.Error.Step], depth: UInt32) throws(Google.ProtocolBuffers.JSON.Error) -> Google.ProtocolBuffers.Message {
        try message(json, named: Google.ProtocolBuffers.JSON.Special.valueName, path: path, depth: try options.deeper(than: depth, path: path))
    }

    private func dynamic(
        _ json: IETF.RFC.`8259`.Value,
        into message: inout Google.ProtocolBuffers.Message,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) {
        switch json {
        case .null:
            try put(.singular(.enum(0)), 1, into: &message, path: path)

        case .number(let number):
            let value = number.double
            guard value.isFinite else { throw Google.ProtocolBuffers.JSON.Error(.range, at: path) }
            try put(.singular(.double(value)), 2, into: &message, path: path)

        case .string(let value):
            try put(.singular(.string(value)), 3, into: &message, path: path)

        case .bool(let value):
            try put(.singular(.bool(value)), 4, into: &message, path: path)

        case .object:
            let held = try self.message(json, named: "google.protobuf.Struct", path: path, depth: try options.deeper(than: depth, path: path))
            try put(.singular(.message(held)), 5, into: &message, path: path)

        case .array:
            let held = try self.message(json, named: "google.protobuf.ListValue", path: path, depth: try options.deeper(than: depth, path: path))
            try put(.singular(.message(held)), 6, into: &message, path: path)
        }
    }

    private func any(
        _ object: IETF.RFC.`8259`.Object,
        into message: inout Google.ProtocolBuffers.Message,
        path: [Google.ProtocolBuffers.JSON.Error.Step],
        depth: UInt32
    ) throws(Google.ProtocolBuffers.JSON.Error) {
        if object.isEmpty { return }
        var url: String?
        var special: IETF.RFC.`8259`.Value?
        for (key, value) in object {
            if key == "@type" { url = try string(value, path: path + [.field(key)]) }
            if key == "value" { special = value }
        }
        guard let url else { throw Google.ProtocolBuffers.JSON.Error(.required(field: "@type"), at: path) }
        guard let name = Google.ProtocolBuffers.`Any`(resourceName: url, value: []).typeName else {
            throw Google.ProtocolBuffers.JSON.Error(.type(name: url), at: path)
        }
        var held = try empty(name, path: path)
        if let kind = Google.ProtocolBuffers.JSON.Special(name) {
            guard let special else { throw Google.ProtocolBuffers.JSON.Error(.required(field: "value"), at: path) }
            if options.unknown == .refuse, let extra = object.keys.first(where: { $0 != "@type" && $0 != "value" }) {
                throw Google.ProtocolBuffers.JSON.Error(.field(name: extra), at: path)
            }
            let deeper = try options.deeper(than: depth, path: path)
            try read(kind, special, into: &held, path: path + [.field("value")], depth: deeper)
        } else {
            let deeper = try options.deeper(than: depth, path: path)
            try fields(object, into: &held, ignoring: "@type", path: path, depth: deeper)
        }
        let bytes: [Byte]
        do throws(Google.ProtocolBuffers.Error) {
            bytes = try held.bytes(limits: options.limits)
        } catch {
            throw Google.ProtocolBuffers.JSON.Error(.wire(error), at: path)
        }
        try put(.singular(.string(url)), 1, into: &message, path: path)
        try put(.singular(.bytes(bytes)), 2, into: &message, path: path)
    }
}
