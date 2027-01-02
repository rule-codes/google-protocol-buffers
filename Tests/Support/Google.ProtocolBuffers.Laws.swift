public import Google_Protocol_Buffers

extension Google.ProtocolBuffers {
    public enum Laws {}
}

extension Google.ProtocolBuffers.Laws {

    public static func message<Value: Google.ProtocolBuffers.WellKnown>(of value: Value) -> Bool {
        do throws(Google.ProtocolBuffers.Error) {
            let read = try Value(value.message)
            return value.message.type == Value.type && read == value
        } catch {
            return false
        }
    }

    public static func bytes<Value: Google.ProtocolBuffers.WellKnown>(of value: Value) -> Bool {
        do throws(Google.ProtocolBuffers.Error) {
            return try Value(decoding: value.bytes()) == value
        } catch {
            return false
        }
    }

    public static func refusal<Value: Google.ProtocolBuffers.WellKnown>(of other: Google.ProtocolBuffers.Message, by _: Value.Type) -> Bool {
        do throws(Google.ProtocolBuffers.Error) {
            _ = try Value(other)
            return false
        } catch {
            return error == .type(name: other.type.name)
        }
    }

    public static func wrapping<Value: Google.ProtocolBuffers.Wrappable>(_ value: Value) -> Bool {
        Value(wrapped: value.wrapped) == value && holds(value.wrapped, Value.self) && message(of: Google.ProtocolBuffers.Wrapper(value))
    }

    public static func kind<Value: Google.ProtocolBuffers.Wrappable>(of _: Value.Type) -> Bool {
        let values: [Google.ProtocolBuffers.Message.Value] = [
            .double(1), .float(1), .int32(1), .int64(1), .uint32(1), .uint64(1), .bool(true), .string("a"), .bytes([]), .enum(1),
            .message(Google.ProtocolBuffers.Empty().message),
        ]
        return values.allSatisfy { (Value(wrapped: $0) != nil) == holds($0, Value.self) }
    }

    static func holds<Value: Google.ProtocolBuffers.Wrappable>(_ value: Google.ProtocolBuffers.Message.Value, _: Value.Type) -> Bool {
        do throws(Google.ProtocolBuffers.Error) {
            var message = try Google.ProtocolBuffers.Message(Value.wrapperName, in: .wellKnown)
            do throws(Google.ProtocolBuffers.Message.Error) {
                try message.set(value, at: "value")
                return true
            } catch {
                return false
            }
        } catch {
            return false
        }
    }
}
