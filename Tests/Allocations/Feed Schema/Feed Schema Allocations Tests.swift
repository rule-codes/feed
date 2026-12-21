#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Feed_Schema
    import SQL
    import SQL_Test_Support
    import Testing

    extension Allocations {
        @Test
        func `Feed_Schema.migrator(for:) allocates 2`() {
            // CEILING: the migrator holds its migrations in an array, each a closure.
            Self.record("Feed_Schema.migrator(for:)", expected: 2) { Benchmark.consume(Feed_Schema.migrator(for: SQL.Recording.self)) }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Feed_Schema.install(_:) allocates 35`() async {
            let database = SQL.Recording()
            // CEILING: the migrator renders and records each statement of the schema.
            await Self.record("Feed_Schema.install(_:)", expected: 35) {
                do { Benchmark.consume(try await Feed_Schema.install(database)) } catch {}
            }
        }
    }
#endif
