public import Feed
import Product_Macro

extension Feed.Screen {
    @Memberwise
    public struct Row: Swift.Hashable, Swift.Sendable {
        public let id: Feed.Entry.ID
        public let title: Swift.String
        public let source: Feed.Source.Name
        public let author: Swift.String
        public let time: Time.Instant
        public let address: IETF.RFC.`3986`.URI?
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
