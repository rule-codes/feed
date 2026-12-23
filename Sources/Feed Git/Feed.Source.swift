#if Git
    public import Feed
    public import Git
    public import Git_Hosting

    extension Feed.Source {
        public init(repository: Git.Repository, hosting: Git.Hosting) {
            self.init(entries: { input throws(Feed.Refusal) in
                let commits: [Git.Commit]
                do throws(Git.Hosting.Failure) {
                    commits = try await hosting.commits(in: repository, since: input.since, limit: input.limit)
                } catch {
                    throw .unavailable
                }
                return commits.map { commit in
                    Feed.Entry(
                        id: Feed.Entry.ID(commit.id.description),
                        source: Feed.Source.name(of: repository),
                        time: commit.time,
                        title: Swift.String(commit.message.prefix { $0 != "\n" }),
                        author: commit.author.name,
                        address: nil
                    )
                }
            })
        }
    }
#endif
