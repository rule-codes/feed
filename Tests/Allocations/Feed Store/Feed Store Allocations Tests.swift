#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Feed
    import Feed_SQL
    import Feed_Store
    import ISO_9075_3
    import SQL
    import SQL_Test_Support
    import Testing

    extension Allocations {
        static let feedStoreDatabase = SQL.Recording()
        static let feedStoreEntry = Feed.Entry(
            id: "a1",
            source: "alpha",
            time: Time.Instant(secondsSinceUnixEpoch: 1_767_225_600),
            title: "first",
            author: "ada",
            address: nil
        )

        @Test
        func `Feed.Entries.init(_:) allocates 2`() {
            // CEILING: the interface keeps its operation as a closure with a context, and its initializer wraps it once more.
            Self.record("Feed.Entries.init(_:)", expected: 2) { Benchmark.consume(Feed.Entries { Self.feedStoreDatabase }) }
        }

        @Test
        func `Feed.Entries.init(_:within:) allocates 3`() {
            // CEILING: as Feed.Entries.init(_:), and the context keeps the narrowed entries.
            let entries = Feed.Entry.Record.all.where { $0.isWithin("owner") }
            Self.record("Feed.Entries.init(_:within:)", expected: 3) {
                Benchmark.consume(Feed.Entries({ Self.feedStoreDatabase }, within: entries))
            }
        }

        @Test
        func `Feed.Ledger.init(_:) allocates 4`() {
            // CEILING: the interface keeps each of its two operations as a closure with a context, and its initializer wraps each once more.
            Self.record("Feed.Ledger.init(_:)", expected: 4) { Benchmark.consume(Feed.Ledger { Self.feedStoreDatabase }) }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Feed.Entries.Newest.answer(_:over:in:) allocates 107`() async {
            // CEILING: the statement is built and rendered for each call, and the recording database keeps it.
            let database = SQL.Recording()
            await Self.record("Feed.Entries.Newest.answer(_:over:in:)", expected: 107) {
                do { _ = try await Feed.Entries.Newest.answer(.init(before: nil, limit: 10), over: database, in: Feed.Entry.Record.all) } catch {}
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Feed.Ledger.Record.answer(_:over:in:) allocates 106`() async {
            // CEILING: the records and the statement are built and rendered for each call, and the recording database keeps it.
            let database = SQL.Recording()
            await Self.record("Feed.Ledger.Record.answer(_:over:in:)", expected: 106) {
                do { try await Feed.Ledger.Record.answer(.init([Self.feedStoreEntry]), over: database, in: ()) } catch {}
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Feed.Ledger.Latest.answer(_:_:in:) allocates 34`() async throws {
            // CEILING: the statement is built and rendered for each call, and the recording database keeps it.
            let database = SQL.Recording()
            try await database.read { connection throws(ISO.`9075`.`3`.Error) in
                Self.record("Feed.Ledger.Latest.answer(_:_:in:)", expected: 34) {
                    do { _ = try Feed.Ledger.Latest.answer(.init(of: "alpha"), connection, in: ()) } catch {}
                }
            }
        }
    }
#endif
