public import JSON_Macros
import JSON_Tagged
import JSON_Time

extension Feed {
    @Coded
    public struct Position: JSON.Coded, Swift.Hashable, Swift.Comparable, Swift.Sendable {
        public let time: Time.Instant
        public let source: Feed.Source.Name
        public let id: Feed.Entry.ID

        public init(time: Time.Instant, source: Feed.Source.Name, id: Feed.Entry.ID) {
            self.time = time
            self.source = source
            self.id = id
        }

        public static func < (lhs: Self, rhs: Self) -> Swift.Bool {
            (lhs.time, lhs.source, lhs.id) < (rhs.time, rhs.source, rhs.id)
        }
    }
}
