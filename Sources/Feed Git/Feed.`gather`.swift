#if Git
    public import Feed
    public import Git
    public import Git_Hosting

    extension Feed {
        public static func gather(
            ofOwners owners: [Git.Hosting.Owner],
            hosting: Git.Hosting,
            into ledger: Feed.Ledger,
            limit: Cardinal = 100
        ) async throws(Feed.Refusal) -> Feed.Gathered {
            let found = await Feed.Source.sources(of: owners, hosting: hosting)
            let gathered = try await gather(from: found.sources, into: ledger, limit: limit)
            return Feed.Gathered(recorded: gathered.recorded, refused: found.refused + gathered.refused)
        }
    }
#endif
