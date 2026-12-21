#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Feed
    import Feed_API
    import HTTP
    import HTTP_Router
    import HTTP_Router_Interface
    import Testing

    extension Allocations {
        struct Unreachable: Swift.Error {}

        static let feedAPIPosition = Feed.Position(time: Time.Instant(secondsSinceUnixEpoch: 1_767_225_600), source: "alpha", id: "a1")
        static let feedAPIError: any Swift.Error = Unreachable()

        @Test
        func `Feed.Entries.Newest.route allocates 11`() {
            // CEILING: the route is built anew on each read, from its method, segment and two query fields.
            Self.record("Feed.Entries.Newest.route", expected: 11) { Benchmark.consume(Feed.Entries.Newest.route) }
        }

        @Test
        func `Feed.Position.description allocates 1`() {
            // CEILING: the description is a new string.
            Self.record("Feed.Position.description", expected: 1) { Benchmark.consume(Self.feedAPIPosition.description) }
        }

        @Test
        func `Feed.Refusal.unreachable(_:) allocates 0`() {
            Self.record("Feed.Refusal.unreachable(_:)", expected: 0) { Benchmark.consume(Feed.Refusal.unreachable(Self.feedAPIError)) }
        }
    }
#endif
