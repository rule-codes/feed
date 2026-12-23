#if Git
    public import Feed
    public import Git
    public import Git_Hosting

    extension Feed.Source {
        public static func name(of repository: Git.Repository) -> Feed.Source.Name {
            Feed.Source.Name("\(name(of: repository.owner))/\(repository.name)")
        }

        public static func name(of owner: Git.Hosting.Owner) -> Feed.Source.Name {
            Feed.Source.Name(owner.name)
        }
    }
#endif
