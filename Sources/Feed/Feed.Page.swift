public import JSON_Macros

extension Feed {
    @Coded
    public struct Page: JSON.Coded, Swift.Hashable, Swift.Sendable {
        public let entries: [Feed.Entry]
        public let more: Swift.Bool

        public init(entries: [Feed.Entry], more: Swift.Bool) {
            self.entries = entries
            self.more = more
        }
    }
}
