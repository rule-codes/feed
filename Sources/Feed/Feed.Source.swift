public import Interface

extension Feed {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable"])
    public struct Source: Source.Interface, Sendable {
        public protocol Interface {
            func entries(since: Time.Instant?, limit: Cardinal) async throws(Feed.Refusal) -> [Feed.Entry]
        }
    }
}
