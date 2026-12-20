public import Feed

extension Feed.Screen {
    public struct Row: Swift.Hashable, Swift.Identifiable, Swift.Sendable {
        public let id: Swift.String
        public let title: Swift.String
        public let source: Swift.String
        public let author: Swift.String
        public let time: Time.Instant
        public let address: IETF.RFC.`3986`.URI?

        public init(
            id: Swift.String,
            title: Swift.String,
            source: Swift.String,
            author: Swift.String,
            time: Time.Instant,
            address: IETF.RFC.`3986`.URI?
        ) {
            self.id = id
            self.title = title
            self.source = source
            self.author = author
            self.time = time
            self.address = address
        }
    }
}

extension Feed.Screen.Row {
    public init(_ entry: Feed.Entry) {
        self.init(
            id: entry.id,
            title: entry.title,
            source: entry.source,
            author: entry.author,
            time: entry.time,
            address: entry.address
        )
    }
}
