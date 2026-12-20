public import Feed

extension Feed {
    public struct Screen: Swift.Hashable, Swift.Sendable {
        public let rows: [Feed.Screen.Row]
        public let older: Swift.Bool

        public init(rows: [Feed.Screen.Row], older: Swift.Bool) {
            self.rows = rows
            self.older = older
        }
    }
}

extension Feed.Screen {
    public init(_ page: Feed.Page) {
        self.init(rows: page.entries.map(Feed.Screen.Row.init), older: page.more)
    }
}
