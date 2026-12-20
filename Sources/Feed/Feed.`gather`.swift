extension Feed {
    public static func gather(
        from sources: [Feed.Source.Name: Feed.Source],
        into ledger: Feed.Ledger,
        limit: Cardinal = 100
    ) async throws(Feed.Refusal) -> Feed.Gathered {
        var recorded = 0
        var refused: [Feed.Source.Name] = []
        for name in sources.keys.sorted() {
            guard let source = sources[name] else { continue }
            let since = try await ledger.latest(of: name)
            let entries: [Feed.Entry]
            do throws(Feed.Refusal) {
                entries = try await source.entries(since: since, limit: limit)
            } catch {
                refused.append(name)
                continue
            }
            try await ledger.record(
                entries.map { Feed.Entry(id: $0.id, source: name, time: $0.time, title: $0.title, author: $0.author, address: $0.address) }
            )
            recorded += entries.count
        }
        return Feed.Gathered(recorded: Cardinal(Swift.UInt(recorded)), refused: refused)
    }
}
