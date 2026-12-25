import JSON_IETF_RFC_3986
public import JSON_Macros
import JSON_Tagged
import JSON_Time
import Product_Macro

extension Feed {
    @Memberwise
    @Coded
    public struct Entry: JSON.Coded, Swift.Hashable, Swift.Sendable {
        public let id: Feed.Entry.ID
        public let source: Feed.Source.Name
        public let time: Time.Instant
        public let title: Swift.String
        public let author: Swift.String
        public let address: IETF.RFC.`3986`.URI?
    }
}

extension Feed.Entry {
    public var position: Feed.Position { Feed.Position(time: time, source: source, id: id) }
}
