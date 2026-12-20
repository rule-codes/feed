import JSON_IETF_RFC_3986
public import JSON_Macros
import JSON_Tagged
import JSON_Time

extension Feed {
    @Coded
    public struct Entry: JSON.Coded, Swift.Hashable, Swift.Sendable {
        public let id: Feed.Entry.ID
        public let source: Feed.Source.Name
        public let time: Time.Instant
        public let title: Swift.String
        public let author: Swift.String
        public let address: IETF.RFC.`3986`.URI?

        public init(
            id: Feed.Entry.ID,
            source: Feed.Source.Name,
            time: Time.Instant,
            title: Swift.String,
            author: Swift.String,
            address: IETF.RFC.`3986`.URI?
        ) {
            self.id = id
            self.source = source
            self.time = time
            self.title = title
            self.author = author
            self.address = address
        }
    }
}

extension Feed.Entry {
    public var position: Feed.Position { Feed.Position(time: time, source: source, id: id) }
}
