import Feed
import Feed_SQL
import Feed_Schema
import Feed_Store
import Feed_Test_Support
import ISO_9075_3
import Interface
import SQL
import SQL_Macros
import SQLite
import SQLite_SQL
import Source
import Standard_Library_Extensions_Test_Support
import Synchronization
import Testing

@Suite(.hang) struct `Feed.Store Tests` {
    @Test func `the feed keeps its laws on SQLite`() async throws {
        let database = try SQLite.Database()
        try await Feed.Schema.install(database)
        #expect(await Feed.Laws.violations(of: Feed.Entries { database }, and: Feed.Ledger { database }) == [])
    }

    @Test func `a source that filters by time keeps the laws of a source`() async {
        let moment = Time.Instant(secondsSinceUnixEpoch: 1_767_225_720)
        let source = Feed.Source(entries: { input throws(Feed.Refusal) in
            let since = input.since
            return Swift.Array(Feed.Laws.entries.filter { entry in since.map { entry.time >= $0 } ?? true }.prefix(Int(UInt(input.limit))))
        })
        #expect(await Feed.Laws.violations(of: source, since: nil, limit: 10) == [])
        #expect(await Feed.Laws.violations(of: source, since: moment, limit: 2) == [])
        let careless = Feed.Source(entries: { _ throws(Feed.Refusal) in Feed.Laws.entries })
        #expect(await Feed.Laws.violations(of: careless, since: moment, limit: 2).count == 2)
    }

    @Test func `gather asks each source only for what is newer than the ledger holds of it`() async throws {
        let database = try SQLite.Database()
        try await Feed.Schema.install(database)
        let ledger = Feed.Ledger { database }
        // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
        let asked = Mutex<[Feed.Source.Name: [Time.Instant?]]>([:])
        func source(_ name: Feed.Source.Name, _ entries: [Feed.Entry]) -> Feed.Source {
            Feed.Source(entries: { input throws(Feed.Refusal) in
                asked.withLock { $0[name, default: []].append(input.since) }
                return entries.filter { entry in input.since.map { entry.time >= $0 } ?? true }
            })
        }
        let alpha = Feed.Laws.entries.filter { $0.source == "alpha" }
        let beta = Feed.Laws.entries.filter { $0.source == "beta" }
        let refusing = Feed.Source(entries: { _ throws(Feed.Refusal) in throw .unavailable })
        let sources: [Feed.Source.Name: Feed.Source] = ["alpha": source("alpha", alpha), "beta": source("beta", beta), "gamma": source("gamma", []), "delta": refusing]

        let first = try await Feed.gather(from: sources, into: ledger)
        let second = try await Feed.gather(from: sources, into: ledger)

        #expect(first == Feed.Gathered(recorded: 6, refused: ["delta"]))
        #expect(second == Feed.Gathered(recorded: 2, refused: ["delta"]))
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

    @Test func `gather records an entry that arrives later with the newest time the ledger holds of its source`() async throws {
        let database = try SQLite.Database()
        try await Feed.Schema.install(database)
        let ledger = Feed.Ledger { database }
        let moment = Time.Instant(secondsSinceUnixEpoch: 1_000)
        let early = Feed.Entry(id: "early", source: "s", time: moment, title: "early", author: "ada", address: nil)
        let late = Feed.Entry(id: "late", source: "s", time: moment, title: "late", author: "ada", address: nil)
        // SAFETY: a Mutex, not an actor: it guards only short appends and reads of this record, none across an await; no atomic holds a collection.
        let given = Mutex<[Feed.Entry]>([early])
        let source = Feed.Source(entries: { input throws(Feed.Refusal) in
            given.withLock { entries in entries.filter { entry in input.since.map { entry.time >= $0 } ?? true } }
        })
        _ = try await Feed.gather(from: ["s": source], into: ledger)
        given.withLock { $0.append(late) }
        _ = try await Feed.gather(from: ["s": source], into: ledger)
        let page = try await Feed.Entries { database }.newest(before: nil, limit: 10)
        #expect(Swift.Set(page.entries.map(\.id)) == ["early", "late"])
        #expect(page.entries.count == 2)
    }

    @Test func `gather names each entry by the source it came from`() async throws {
        let database = try SQLite.Database()
        try await Feed.Schema.install(database)
        let given = Feed.Laws.entries[0]
        let source = Feed.Source(entries: { _ throws(Feed.Refusal) in [given] })
        _ = try await Feed.gather(from: ["named": source], into: Feed.Ledger { database })
        let page = try await Feed.Entries { database }.newest(before: nil, limit: 10)
        #expect(page.entries.map(\.source) == ["named"])
    }

    @Test func `a feed within names gives the entries of those sources and of the sources under them, and no others`() async throws {
        let database = try SQLite.Database()
        try await Feed.Schema.install(database)
        let moment = Time.Instant(secondsSinceUnixEpoch: 1_000)
        func entry(_ source: Feed.Source.Name) -> Feed.Entry {
            Feed.Entry(id: "1", source: source, time: moment, title: "\(source)", author: "ada", address: nil)
        }
        let sources: [Feed.Source.Name] = ["owner", "owner/a", "owner/b", "ownership/c", "other/d", "o%/e"]
        try await Feed.Ledger { database }.record(sources.map(entry))
        func within(_ names: [Feed.Source.Name]) async throws -> Swift.Set<Feed.Source.Name> {
            let followed = names.reduce(into: Feed.Entry.Record.none) { (any: inout SQL.Where<Feed.Entry.Record>, name) in
                any = any.or(Feed.Entry.Record.where { $0.isWithin("\(name)") })
            }
            let page = try await Feed.Entries({ database }, within: followed).newest(before: nil, limit: 10)
            return Swift.Set(page.entries.map(\.source))
        }
        #expect(try await within(["owner"]) == ["owner", "owner/a", "owner/b"])
        #expect(try await within(["owner", "other"]) == ["owner", "owner/a", "owner/b", "other/d"])
        #expect(try await within(["o%"]) == ["o%/e"])
        #expect(try await within(["owner/a"]) == ["owner/a"])
        #expect(try await within([]) == [])
    }

    @Test func `entries of two sources with one id and one time are each on a page of their own`() async throws {
        let database = try SQLite.Database()
        try await Feed.Schema.install(database)
        let moment = Time.Instant(secondsSinceUnixEpoch: 1_000)
        let sources: [Feed.Source.Name] = ["gamma", "beta", "alpha"]
        try await Feed.Ledger { database }.record(sources.map { Feed.Entry(id: "1", source: $0, time: moment, title: "same", author: "ada", address: nil) })
        let feed = Feed.Entries { database }
        var walked: [Feed.Source.Name] = []
        var more = true
        var position: Feed.Position?
        while more, walked.count < 10 {
            let page = try await feed.newest(before: position, limit: 1)
            walked += page.entries.map(\.source)
            position = page.entries.last?.position
            more = page.more
        }
        #expect(walked == sources)
    }

    @Test func `a database without the feed's tables refuses`() async throws {
        let database = try SQLite.Database()
        await #expect(throws: Feed.Refusal.unavailable) {
            try await Feed.Entries { database }.newest(before: nil, limit: 10)
        }
    }

    @Test func `a page with an entry whose stored address is no address refuses`() async throws {
        let database = try SQLite.Database()
        try await Feed.Schema.install(database)
        try await Feed.Ledger { database }.record(Feed.Laws.entries)
        try await database.write { connection throws(ISO.`9075`.`3`.Error) in
            try Feed.Entry.Record.all.of("beta").update { $0.address = #bind("http://[") }.execute(connection)
        }
        await #expect(throws: Feed.Refusal.unavailable) {
            try await Feed.Entries { database }.newest(before: nil, limit: 10)
        }
        #expect(try await Feed.Ledger { database }.latest(of: "beta") == Feed.Laws.entries[3].time)
    }

    @Test func `a ledger over a database without the feed's tables refuses`() async throws {
        let database = try SQLite.Database()
        let ledger = Feed.Ledger { database }
        await #expect(throws: Feed.Refusal.unavailable) { try await ledger.record(Feed.Laws.entries) }
        await #expect(throws: Feed.Refusal.unavailable) { try await ledger.latest(of: "alpha") }
    }

    @Test func `a database that is not there refuses every call but the record of no entries`() async throws {
        let entries = Feed.Entries { () -> SQLite.Database? in nil }
        let ledger = Feed.Ledger { () -> SQLite.Database? in nil }
        await #expect(throws: Feed.Refusal.unavailable) { try await entries.newest(before: nil, limit: 10) }
        await #expect(throws: Feed.Refusal.unavailable) { try await ledger.record(Feed.Laws.entries) }
        await #expect(throws: Feed.Refusal.unavailable) { try await ledger.latest(of: "alpha") }
        try await ledger.record([])
    }

    @Test func `an operation that is not implemented refuses as unavailable`() {
        let error = Interface.Unimplemented.Error(
            interface: "Feed.Entries",
            operation: "newest",
            location: Source.Location(fileID: "Module/File.swift", filePath: "/Module/File.swift", line: 3, column: 1)
        )
        #expect(Feed.Refusal.unimplemented(error) == .unavailable)
    }
}
