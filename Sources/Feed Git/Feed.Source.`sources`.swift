#if Git
    public import Feed
    public import Git
    public import Git_Hosting

    extension Feed.Source {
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

        public static func sources(
            of owners: [Git.Hosting.Owner],
            hosting: Git.Hosting
        ) async -> (sources: [Feed.Source.Name: Feed.Source], refused: [Feed.Source.Name]) {
            var sources: [Feed.Source.Name: Feed.Source] = [:]
            var refused: [Feed.Source.Name] = []
            for owner in owners {
                do throws(Feed.Refusal) {
                    for (name, source) in try await self.sources(of: owner, hosting: hosting) {
                        sources[name] = source
                    }
                } catch {
                    refused.append(name(of: owner))
                }
            }
            return (sources, refused)
        }
    }
#endif
