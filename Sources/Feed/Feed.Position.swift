public import JSON_Macros
import JSON_Time

extension Feed {
    @Coded
    public struct Position: JSON.Coded, Swift.Hashable, Swift.Sendable {
        public let time: Time.Instant
        public let id: Swift.String

        public init(time: Time.Instant, id: Swift.String) {
            self.time = time
            self.id = id
        }
    }
}
