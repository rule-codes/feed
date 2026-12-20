public import Feed

extension Feed.Screen {
    public struct Row: Swift.Hashable, Swift.Sendable {
        public let id: Feed.Entry.ID
        public let title: Swift.String
        public let source: Feed.Source.Name
        public let author: Swift.String
        public let time: Time.Instant
        public let address: IETF.RFC.`3986`.URI?

        public init(
            id: Feed.Entry.ID,
            title: Swift.String,
            source: Feed.Source.Name,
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
    public var position: Feed.Position { Feed.Position(time: time, source: source, id: id) }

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
