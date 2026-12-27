public import Google

extension Google.ProtocolBuffers {

    public struct Limits: Sendable, Hashable {

        public var depth: UInt32

        public var size: UInt32

        public init(depth: UInt32 = 100, size: UInt32 = 0x7fff_ffff) {
            self.depth = depth
            self.size = size
        }
    }
}

extension Google.ProtocolBuffers.Limits {

    func check(size count: Int) throws(Google.ProtocolBuffers.Error) {
        guard count <= size else { throw .size(limit: size) }
    }

    package func deeper(than reached: UInt32) throws(Google.ProtocolBuffers.Error) -> UInt32 {
        guard reached < depth else { throw .depth(limit: depth) }
        return reached + 1
    }
}
