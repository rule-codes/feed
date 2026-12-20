public import Interface

extension Feed {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable"])
    public struct Ledger: Ledger.Interface, Sendable {
        public protocol Interface {
            func record(_ entries: [Feed.Entry]) async throws(Feed.Refusal)
            func latest(of source: Feed.Source.Name) async throws(Feed.Refusal) -> Time.Instant?
        }
    }
}
