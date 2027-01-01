#if Git
    import Feed
    import Feed_Git
    import Git
    import Git_Hosting
    import Standard_Library_Extensions_Test_Support
    import Testing

    @Suite(.hang) struct `Feed.Source+Git Tests` {
        static let owner = Git.Hosting.Owner(name: "owner")
        static let alpha = Git.Repository(owner: owner, name: "alpha")
        static let beta = Git.Repository(owner: owner, name: "beta")
        static let author = Git.Commit.Author(name: "Ada", address: "ada@example.com")

        static func commit(_ id: Swift.String, _ message: Swift.String, _ seconds: Swift.Int64) throws -> Git.Commit {
            Git.Commit(
                id: try Git.Object.ID(id),
                message: message,
                author: author,
                time: Time.Instant(secondsSinceUnixEpoch: seconds)
            )
        }

        static func hosting() throws -> Git.Hosting {
            let commits = [
                try commit(Swift.String(repeating: "a", count: 40), "Add feed\n\nLong body", 200),
                try commit(Swift.String(repeating: "b", count: 40), "First", 100),
            ]
            return Git.Hosting(
                repositories: { _ throws(Git.Hosting.Failure) in [alpha, beta] },
                commits: { input throws(Git.Hosting.Failure) in
                    guard input.repository == alpha else { throw .unavailable }
                    return commits.filter { commit in input.since.map { commit.time >= $0 } ?? true }
                }
            )
        }

        @Test func `a repository is a source whose entries are its commits`() async throws {
            let source = Feed.Source(repository: Self.alpha, hosting: try Self.hosting())
            let entries = try await source.entries(since: nil, limit: 10)
            #expect(entries.map(\.id) == [Feed.Entry.ID(Swift.String(repeating: "a", count: 40)), Feed.Entry.ID(Swift.String(repeating: "b", count: 40))])
            #expect(entries.map(\.title) == ["Add feed", "First"])
            #expect(entries.map(\.author) == ["Ada", "Ada"])
            #expect(entries.map(\.time) == [Time.Instant(secondsSinceUnixEpoch: 200), Time.Instant(secondsSinceUnixEpoch: 100)])
            #expect(entries.map(\.source) == ["owner/alpha", "owner/alpha"])
            let newer = try await source.entries(since: Time.Instant(secondsSinceUnixEpoch: 200), limit: 10)
            #expect(newer.map(\.title) == ["Add feed"])
        }

        @Test func `a source of a repository the hosting refuses refuses`() async throws {
            let source = Feed.Source(repository: Self.beta, hosting: try Self.hosting())
            await #expect(throws: Feed.Refusal.unavailable) {
                try await source.entries(since: nil, limit: 10)
            }
        }

        @Test func `a repository's source is named under its owner's name`() {
            #expect(Feed.Source.name(of: Self.owner) == "owner")
            #expect(Feed.Source.name(of: Self.alpha) == "owner/alpha")
        }

        @Test func `the sources of an owner are named by owner and name`() async throws {
            let sources = try await Feed.Source.sources(of: Self.owner, hosting: try Self.hosting())
            #expect(sources.keys.sorted() == ["owner/alpha", "owner/beta"])
        }

        @Test func `an owner whose repositories cannot be read is named refused and the others are gathered`() async throws {
            let hosting = Git.Hosting(
                repositories: { input throws(Git.Hosting.Failure) in
                    guard input.owner == Self.owner else { throw .unavailable }
                    return [Self.alpha]
                },
                commits: { _ throws(Git.Hosting.Failure) in [] }
            )
            let broken = Git.Hosting.Owner(name: "broken")
            let found = await Feed.Source.sources(of: [broken, Self.owner], hosting: hosting)
            #expect(found.sources.keys.sorted() == ["owner/alpha"])
            #expect(found.refused == ["broken"])
        }

        @Test func `gather records what the owners' repositories hold and names those it could not read`() async throws {
            let ledger = Feed.Ledger(
                record: { _ throws(Feed.Refusal) in },
                latest: { _ throws(Feed.Refusal) in nil }
            )
            let gathered = try await Feed.gather(ofOwners: [Self.owner], hosting: try Self.hosting(), into: ledger)
            #expect(gathered == Feed.Gathered(recorded: 2, refused: ["owner/beta"]))
        }
    }
#endif
