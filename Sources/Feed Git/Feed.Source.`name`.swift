#if Git
    public import Feed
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
                        title: Swift.String(commit.message.split(separator: "\n", maxSplits: 1, omittingEmptySubsequences: false).first ?? ""),
                        author: commit.author.name,
                        address: nil
                    )
                }
            })
        }

        public static func name(of repository: Git.Repository) -> Feed.Source.Name {
            Feed.Source.Name("\(name(of: repository.owner))/\(repository.name)")
        }

        public static func name(of owner: Git.Hosting.Owner) -> Feed.Source.Name {
            Feed.Source.Name(owner.name)
        }

        public static func sources(
            of owner: Git.Hosting.Owner,
            hosting: Git.Hosting
        ) async throws(Feed.Refusal) -> [Feed.Source.Name: Feed.Source] {
            let repositories: [Git.Repository]
            do throws(Git.Hosting.Failure) {
                repositories = try await hosting.repositories(of: owner)
            } catch {
                throw .unavailable
            }
            var sources: [Feed.Source.Name: Feed.Source] = [:]
            for repository in repositories {
                sources[name(of: repository)] = Feed.Source(repository: repository, hosting: hosting)
            }
            return sources
        }
    }
#endif
