#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Feed
    import Feed_View
    import Testing

    extension Allocations {
        static let feedViewTime = Time.Instant(secondsSinceUnixEpoch: 1_767_225_600)
        static let feedViewEntry = Feed.Entry(id: "a1", source: "alpha", time: feedViewTime, title: "first", author: "ada", address: nil)
        static let feedViewPage = Feed.Page(entries: [feedViewEntry], more: true)
        static let feedViewRow = Feed.Screen.Row(feedViewEntry)

        @Test
        func `Feed.Screen.Row.init(id:title:source:author:time:address:) allocates 0`() {
            Self.record("Feed.Screen.Row.init(id:title:source:author:time:address:)", expected: 0) {
                Benchmark.consume(Feed.Screen.Row(id: "a1", title: "first", source: "alpha", author: "ada", time: Self.feedViewTime, address: nil))
            }
        }

        @Test
        func `Feed.Screen.Row.init(_:) allocates 0`() {
            Self.record("Feed.Screen.Row.init(_:)", expected: 0) { Benchmark.consume(Feed.Screen.Row(Self.feedViewEntry)) }
        }

        @Test
        func `Feed.Screen.Row.position allocates 0`() {
            Self.record("Feed.Screen.Row.position", expected: 0) { Benchmark.consume(Self.feedViewRow.position) }
        }

        @Test
        func `Feed.Screen.init(rows:older:) allocates 0`() {
            Self.record("Feed.Screen.init(rows:older:)", expected: 0) { Benchmark.consume(Feed.Screen(rows: [], older: false)) }
        }

        @Test
        func `Feed.Screen.init(_:) allocates 1`() {
            // CEILING: the rows are a new array.
            Self.record("Feed.Screen.init(_:)", expected: 1) { Benchmark.consume(Feed.Screen(Self.feedViewPage)) }
        }
    }
#endif
