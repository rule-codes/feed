#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Feed
    import Feed_Store
    import SQL
    import SQL_Test_Support
    import Testing

    extension Allocations {
        static let feedStoreDatabase = SQL.Recording()

        @Test
        func `Feed.Entries.init(_:) allocates 1`() {
            // CEILING: the interface keeps its operation as a closure with a context.
            Self.record("Feed.Entries.init(_:)", expected: 1) { Benchmark.consume(Feed.Entries { Self.feedStoreDatabase }) }
        }

        @Test
        func `Feed.Entries.init(_:within:) allocates 2`() {
            // CEILING: the interface keeps its operation and the narrowing names as closures with a context.
            Self.record("Feed.Entries.init(_:within:)", expected: 2) {
                Benchmark.consume(Feed.Entries({ Self.feedStoreDatabase }, within: { () throws(Feed.Refusal) in [] }))
            }
        }

        @Test
        func `Feed.Ledger.init(_:) allocates 2`() {
            // CEILING: the interface keeps its two operations as closures with a context.
            Self.record("Feed.Ledger.init(_:)", expected: 2) { Benchmark.consume(Feed.Ledger { Self.feedStoreDatabase }) }
        }
    }
#endif
