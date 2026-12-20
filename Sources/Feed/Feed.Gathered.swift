extension Feed {
    public struct Gathered: Swift.Hashable, Swift.Sendable {
        public let recorded: Cardinal
        public let refused: [Feed.Source.Name]

        public init(recorded: Cardinal, refused: [Feed.Source.Name]) {
            self.recorded = recorded
            self.refused = refused
        }
    }
}
