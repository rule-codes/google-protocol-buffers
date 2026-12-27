internal import Google_Protocol_Buffers

extension Google.ProtocolBuffers.JSON.Options {

    func deeper(than depth: UInt32, path: [Google.ProtocolBuffers.JSON.Error.Step]) throws(Google.ProtocolBuffers.JSON.Error) -> UInt32 {
        guard depth < limits.depth else { throw Google.ProtocolBuffers.JSON.Error(.depth(limit: limits.depth), at: path) }
        return depth + 1
    }
}
