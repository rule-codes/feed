#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Feed
    import Feed_HTML
    import Feed_View
    import HTML
    import Testing

    extension Allocations {
        static let feedHTMLRow = Feed.Screen.Row(
            id: "a1",
            title: "first",
            source: "alpha",
            author: "ada",
            time: Time.Instant(secondsSinceUnixEpoch: 1_767_225_600),
            address: nil
        )
        static let feedHTMLScreen = Feed.Screen(rows: [feedHTMLRow], older: true)

        @Test
        func `Feed.Screen.Row.body allocates 26`() {
            // CEILING: the view tree holds the row's strings, its stamp and its attributes.
            Self.record("Feed.Screen.Row.body", expected: 26) { Benchmark.consume(Self.feedHTMLRow.body) }
        }

        @Test
        func `Feed.Screen.body allocates 2`() {
            // CEILING: the view tree holds the rows and the class attribute.
            Self.record("Feed.Screen.body", expected: 2) { Benchmark.consume(Self.feedHTMLScreen.body) }
        }
    }
#endif
