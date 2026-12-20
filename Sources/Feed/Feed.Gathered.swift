extension Feed {
    public struct Gathered: Swift.Hashable, Swift.Sendable {
        public let recorded: Cardinal
        public let refused: [Swift.String]

        public init(recorded: Cardinal, refused: [Swift.String]) {
            self.recorded = recorded
            self.refused = refused
        }
    }
}
