import Feed
import Feed_SQL
import Feed_Schema
import Feed_Store
import Feed_Test_Support
import Foundation
import PostgreSQL
import PostgreSQL_SQL
import PostgreSQL_Test_Support
import SQL
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(
    .enabled(if: ProcessInfo.processInfo.environment["POSTGRES_HOST"] != nil),
    .postgreSQL(),
    .hang
)
struct `Feed.Store Tests` {
    static func installed() async throws -> PostgreSQL.Database {
        let database = try PostgreSQL.Test.Database.database
        try await Feed.Schema.install(database)
        return database
    }

    @Test func `the feed keeps its laws on PostgreSQL`() async throws {
        let database = try await Self.installed()
        #expect(await Feed.Laws.violations(of: Feed.Entries { database }, and: Feed.Ledger { database }) == [])
    }

    @Test func `a feed within names gives the entries of those sources and of the sources under them, and no others`() async throws {
        let database = try await Self.installed()
        let moment = Time.Instant(secondsSinceUnixEpoch: 1_000)
        func entry(_ source: Feed.Source.Name) -> Feed.Entry {
            Feed.Entry(id: "1", source: source, time: moment, title: "\(source)", author: "ada", address: nil)
        }
        let sources: [Feed.Source.Name] = ["owner", "owner/a", "owner/B", "Owner/c", "ownership/c", "other/d", "o%/e"]
        try await Feed.Ledger { database }.record(sources.map(entry))
        func within(_ names: [Feed.Source.Name]) async throws -> Swift.Set<Feed.Source.Name> {
            let followed = names.reduce(into: Feed.Entry.Record.none) { (any: inout SQL.Where<Feed.Entry.Record>, name) in
                any = any.or(Feed.Entry.Record.where { $0.isWithin("\(name)") })
            }
            let page = try await Feed.Entries({ database }, within: followed).newest(before: nil, limit: 10)
            return Swift.Set(page.entries.map(\.source))
        }
        #expect(try await within(["owner"]) == ["owner", "owner/a", "owner/B"])
        #expect(try await within(["owner", "other"]) == ["owner", "owner/a", "owner/B", "other/d"])
        #expect(try await within(["o%"]) == ["o%/e"])
        #expect(try await within(["owner/a"]) == ["owner/a"])
        #expect(try await within([]) == [])
    }
}
