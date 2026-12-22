import Feed
import Feed_API
import Feed_Schema
import Feed_Store
import Feed_Test_Support
import HTTP
import HTTP_Router
import HTTP_Router_Interface
import SQLite
import SQLite_SQL
import Testing

@Suite(.timeLimit(.minutes(1))) struct `Feed.Entries Tests` {
    @Test func `every call sent through the transport equals the store's answer called directly`() async throws {
        let database = try SQLite.Database()
        try await Feed.Schema.install(database)
        try await Feed.Ledger { database }.record(Feed.Laws.entries)
        let entries = Feed.Entries { database }
        let positions: [Feed.Position?] = [nil, Feed.Laws.entries[2].position, Feed.Position(time: Feed.Laws.entries[0].time, source: "al:pha/x", id: "a:1")]
        for before in positions {
            for limit: Cardinal in [0, 1, 3, 100] {
                #expect(await HTTP.Law.answers(Feed.Entries.Newest.self, .init(before: before, limit: limit), as: entries))
            }
        }
    }

    @Test func `each call reads back from its one HTTP form`() throws {
        #expect(try HTTP.Law.reads(Feed.Entries.Call.newest(before: nil, limit: 7), with: Feed.Entries.router))
        #expect(
            try HTTP.Law.reads(
                Feed.Entries.Call.newest(before: Feed.Laws.entries[1].position, limit: 7),
                with: Feed.Entries.router
            )
        )
    }

    @Test func `a client that cannot reach the server or cannot read its answer refuses`() async {
        struct Unreachable: Swift.Error {}
        let unreachable = Feed.Entries(sending: { _ throws(Unreachable) -> HTTP.Router.Response in throw Unreachable() })
        let unreadable = Feed.Entries(sending: { _ throws(Never) -> HTTP.Router.Response in .blank })
        for entries in [unreachable, unreadable] {
            await #expect(throws: Feed.Refusal.unavailable) {
                try await entries.newest(before: nil, limit: 1)
            }
        }
    }
}
