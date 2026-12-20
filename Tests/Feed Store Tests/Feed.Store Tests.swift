import Feed
import Feed_Schema
import Feed_Store
import Feed_Test_Support
import SQLite
import Synchronization
import Testing

@Suite(.timeLimit(.minutes(1))) struct `Feed.Store Tests` {
    @Test func `the feed keeps its laws on SQLite`() async throws {
        let database = try SQLite.Database()
        try await Feed_Schema.install(database)
        #expect(await Feed.Laws.violations(of: Feed.Entries { database }, and: Feed.Ledger { database }) == [])
    }

    @Test func `gather asks each source only for what is newer than the ledger holds of it`() async throws {
        let database = try SQLite.Database()
        try await Feed_Schema.install(database)
        let ledger = Feed.Ledger { database }
        let asked = Mutex<[Swift.String: [Time.Instant?]]>([:])
        func source(_ name: Swift.String, _ entries: [Feed.Entry]) -> Feed.Source {
            Feed.Source(entries: { input throws(Feed.Refusal) in
                asked.withLock { $0[name, default: []].append(input.since) }
                return entries.filter { entry in input.since.map { entry.time > $0 } ?? true }
            })
        }
        let alpha = Feed.Laws.entries.filter { $0.source == "alpha" }
        let beta = Feed.Laws.entries.filter { $0.source == "beta" }
        let refusing = Feed.Source(entries: { _ throws(Feed.Refusal) in throw .unavailable })
        let sources = ["alpha": source("alpha", alpha), "beta": source("beta", beta), "gamma": source("gamma", []), "delta": refusing]

        let first = try await Feed.gather(from: sources, into: ledger)
        let second = try await Feed.gather(from: sources, into: ledger)

        #expect(first == Feed.Gathered(recorded: 5, refused: ["delta"]))
        #expect(second == Feed.Gathered(recorded: 0, refused: ["delta"]))
        #expect(
            asked.withLock { $0 } == [
                "alpha": [nil, alpha.map(\.time).max()],
                "beta": [nil, beta.map(\.time).max()],
                "gamma": [nil, nil],
            ]
        )
        let page = try await Feed.Entries { database }.newest(before: nil, limit: 10)
        #expect(Swift.Set(page.entries) == Swift.Set(Feed.Laws.entries))
    }

    @Test func `gather names each entry by the source it came from`() async throws {
        let database = try SQLite.Database()
        try await Feed_Schema.install(database)
        let given = Feed.Laws.entries[0]
        let source = Feed.Source(entries: { _ throws(Feed.Refusal) in [given] })
        _ = try await Feed.gather(from: ["named": source], into: Feed.Ledger { database })
        let page = try await Feed.Entries { database }.newest(before: nil, limit: 10)
        #expect(page.entries.map(\.source) == ["named"])
    }
}
