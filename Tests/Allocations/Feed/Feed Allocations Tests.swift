#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Feed
    import Interface
    import Source
    import Testing
    import Text

    extension Allocations {
        static let feedTime = Time.Instant(secondsSinceUnixEpoch: 1_767_225_600)
        static let feedEntry = Feed.Entry(id: "a1", source: "alpha", time: feedTime, title: "first", author: "ada", address: nil)
        static let feedPosition = Feed.Position(time: feedTime, source: "alpha", id: "a1")
        static let feedLater = Feed.Position(time: feedTime, source: "beta", id: "a1")
        static let feedLedger = Feed.Ledger(
            record: { _ throws(Feed.Refusal) in },
            latest: { _ throws(Feed.Refusal) in nil }
        )
        static let feedUnimplemented = Interface.Unimplemented.Error(
            interface: "Feed.Entries",
            operation: "newest",
            location: Source.Location(fileID: "a", filePath: "/a", line: Text.Line.Number(1), column: Text.Line.Column(_unchecked: Cardinal.one))
        )
        static let feedSources: [Feed.Source.Name: Feed.Source] = [
            "alpha": Feed.Source(entries: { _ throws(Feed.Refusal) in [feedEntry] })
        ]

        @Test
        func `Feed.Entry.init(id:source:time:title:author:address:) allocates 0`() {
            Self.record("Feed.Entry.init(id:source:time:title:author:address:)", expected: 0) {
                Benchmark.consume(Feed.Entry(id: "a1", source: "alpha", time: Self.feedTime, title: "first", author: "ada", address: nil))
            }
        }

        @Test
        func `Feed.Entry.position allocates 0`() {
            Self.record("Feed.Entry.position", expected: 0) { Benchmark.consume(Self.feedEntry.position) }
        }

        @Test
        func `Feed.Position.init(time:source:id:) allocates 0`() {
            Self.record("Feed.Position.init(time:source:id:)", expected: 0) {
                Benchmark.consume(Feed.Position(time: Self.feedTime, source: "alpha", id: "a1"))
            }
        }

        @Test
        func `Feed.Position.< allocates 0`() {
            Self.record("Feed.Position.<(_:_:)", expected: 0) { Benchmark.consume(Self.feedPosition < Self.feedLater) }
        }

        @Test
        func `Feed.Page.init(entries:more:) allocates 0`() {
            Self.record("Feed.Page.init(entries:more:)", expected: 0) { Benchmark.consume(Feed.Page(entries: [], more: false)) }
        }

        @Test
        func `Feed.Gathered.init(recorded:refused:) allocates 0`() {
            Self.record("Feed.Gathered.init(recorded:refused:)", expected: 0) { Benchmark.consume(Feed.Gathered(recorded: 1, refused: [])) }
        }

        @Test
        func `Feed.Refusal.unimplemented(_:) allocates 0`() {
            Self.record("Feed.Refusal.unimplemented(_:)", expected: 0) {
                Benchmark.consume(Feed.Refusal.unimplemented(Self.feedUnimplemented))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Feed.gather(from:into:limit:) allocates 3`() async {
            // CEILING: the sorted names, the refused names and the recorded entries are arrays.
            await Self.record("Feed.gather(from:into:limit:)", expected: 3) {
                do { Benchmark.consume(try await Feed.gather(from: Self.feedSources, into: Self.feedLedger, limit: 10)) } catch {}
            }
        }
    }
#endif
