#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Feed
    import Feed_Git
    import Git
    import Git_Hosting
    import Testing

    extension Allocations {
        static let feedGitOwner = Git.Hosting.Owner(name: "rule-codes")
        static let feedGitRepository = Git.Repository(owner: feedGitOwner, name: "swift-collections")
        static let feedGitHosting = Git.Hosting(
            repositories: { _ throws(Git.Hosting.Failure) in [feedGitRepository] },
            commits: { _ throws(Git.Hosting.Failure) in [] }
        )
        static let feedGitLedger = Feed.Ledger(
            record: { _ throws(Feed.Refusal) in },
            latest: { _ throws(Feed.Refusal) in nil }
        )

        @Test
        func `Feed.Source.name(of: Git.Hosting.Owner) allocates 0`() {
            Self.record("Feed.Source.name(of: Git.Hosting.Owner)", expected: 0) { Benchmark.consume(Feed.Source.name(of: Self.feedGitOwner)) }
        }

        @Test
        func `Feed.Source.name(of: Git.Repository) allocates 1`() {
            // CEILING: the name joins the owner's name and the repository's name in one new string.
            Self.record("Feed.Source.name(of: Git.Repository)", expected: 1) { Benchmark.consume(Feed.Source.name(of: Self.feedGitRepository)) }
        }

        @Test
        func `Feed.Source.init(repository:hosting:) allocates 1`() {
            // CEILING: the source keeps its operation as a closure with a context.
            Self.record("Feed.Source.init(repository:hosting:)", expected: 1) {
                Benchmark.consume(Feed.Source(repository: Self.feedGitRepository, hosting: Self.feedGitHosting))
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Feed.Source.sources of an owner allocates 3`() async {
            // CEILING: the repositories, the sources by name and each source's name are new.
            await Self.record("Feed.Source.sources(of: Git.Hosting.Owner, hosting: Git.Hosting)", expected: 3) {
                do { Benchmark.consume(try await Feed.Source.sources(of: Self.feedGitOwner, hosting: Self.feedGitHosting)) } catch {}
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Feed.Source.sources of owners allocates 4`() async {
            // CEILING: the sources by name, each source's name and the refused names are new.
            await Self.record("Feed.Source.sources(of: [Git.Hosting.Owner], hosting: Git.Hosting)", expected: 4) {
                Benchmark.consume(await Feed.Source.sources(of: [Self.feedGitOwner], hosting: Self.feedGitHosting).refused)
            }
        }

        @Test(.timeLimit(.minutes(1)))
        func `Feed.gather(ofOwners:hosting:into:limit:) allocates 5`() async {
            // CEILING: the sources, each source's name, the sorted names and the refused names are new.
            await Self.record("Feed.gather(ofOwners:hosting:into:limit:)", expected: 5) {
                do { Benchmark.consume(try await Feed.gather(ofOwners: [Self.feedGitOwner], hosting: Self.feedGitHosting, into: Self.feedGitLedger, limit: 10)) } catch {}
            }
        }
    }
#endif
