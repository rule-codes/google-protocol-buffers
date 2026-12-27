extension Swift.FixedWidthInteger {

    @inlinable
    package init?(isNegative: Bool, magnitude: UInt64) {
        guard isNegative else {
            self.init(exactly: magnitude)
            return
        }
        guard magnitude <= Int64.min.magnitude else { return nil }
        self.init(exactly: Int64(truncatingIfNeeded: 0 &- magnitude))
    }
}
