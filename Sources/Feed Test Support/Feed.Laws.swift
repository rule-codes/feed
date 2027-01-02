public import Feed
public import SQL_Test_Support

extension Feed {
    public enum Laws {}
}

extension Feed.Laws {
    static func instant(_ seconds: Int64) -> Time.Instant {
        Time.Instant(secondsSinceUnixEpoch: seconds)
    }

    static func address(_ text: Swift.String) -> IETF.RFC.`3986`.URI? {
        do throws(IETF.RFC.`3986`.Error) {
            return try IETF.RFC.`3986`.URI(text)
        } catch {
            return nil
        }
    }

    public static let entries: [Feed.Entry] = [
        Feed.Entry(id: "a1", source: "alpha", time: instant(1_767_225_600), title: "first", author: "ada", address: address("https://example.com/a1")),
        Feed.Entry(id: "b1", source: "beta", time: instant(1_767_225_660), title: "ü, a slash / and a quote \"", author: "grace", address: nil),
        Feed.Entry(id: "a2", source: "alpha", time: instant(1_767_225_720), title: "same moment", author: "ada", address: address("https://example.com/a2")),
        Feed.Entry(id: "b2", source: "beta", time: instant(1_767_225_720), title: "same moment", author: "edsger", address: address("https://example.com/b2")),
        Feed.Entry(id: "a3", source: "alpha", time: instant(1_767_225_780), title: "last", author: "ada", address: address("https://example.com/a3?x=1#y")),
        Feed.Entry(id: "a1", source: "beta", time: instant(1_767_225_690), title: "same id, other source", author: "grace", address: nil),
    ]

    public static func violations(of entries: Feed.Entries, and ledger: Feed.Ledger) async -> [SQL_Test_Support::Laws.Violation] {
        let laws = SQL_Test_Support::Laws.Collector()
        func newest(_ before: Feed.Position?, _ limit: Cardinal) async -> Feed.Page? {
            await laws.attempt("the feed is read") { () throws(Feed.Refusal) in try await entries.newest(before: before, limit: limit) }
        }
        func latest(_ source: Feed.Source.Name) async -> Time.Instant?? {
            await laws.attempt("the latest of a source is read") { () throws(Feed.Refusal) in try await ledger.latest(of: source) }
        }
        let empty = Feed.Page(entries: [], more: false)
        laws.expect("an empty feed has no entries and no more", await newest(nil, 10), empty)
        laws.expect("an empty ledger holds no time of a source", await latest("alpha"), .some(nil))
        await laws.attempt("no entries are recorded") { () throws(Feed.Refusal) in try await ledger.record([]) }
        laws.expect("recording no entries keeps the feed empty", await newest(nil, 10), empty)

        await laws.attempt("the entries are recorded") { () throws(Feed.Refusal) in try await ledger.record(Self.entries) }
        await laws.attempt("the same entries are recorded again") { () throws(Feed.Refusal) in try await ledger.record(Self.entries.reversed()) }
        let ordered = Self.entries.sorted { $0.position > $1.position }
        let all = await newest(nil, 10)
        laws.expect("every source is in one order, newest first, then by source, then by id, each entry once and as it was given, and one id from two sources is two entries", all?.entries, ordered)
        laws.expect("a bound past the feed gives every entry and no more", all?.more, false)

        laws.expect("the newest come first, and the bound says more are left", await newest(nil, 2), .init(entries: Swift.Array(ordered.prefix(2)), more: true))
        var walked: [Feed.Entry] = []
        var position: Feed.Position?
        var pages = 0
        while pages < 10 {
            pages += 1
            guard let page = await newest(position, 2) else { break }
            walked += page.entries
            guard page.more, let last = page.entries.last else { break }
            position = last.position
        }
        laws.expect("pages after each position walk every entry once, in order", walked, ordered)
        laws.expect(
            "a page of two starts after an entry at the same moment",
            await newest(ordered.dropFirst().first?.position, 1),
            .init(entries: Swift.Array(ordered.dropFirst(2).prefix(1)), more: true)
        )
        laws.expect("before the oldest there is nothing", await newest(ordered.last?.position, 10), empty)
        laws.expect("a bound of zero gives no entry, and no start of a next page", await newest(nil, 0), empty)

        laws.expect("the ledger holds the newest time of a source", await latest("alpha"), .some(instant(1_767_225_780)))
        laws.expect("the ledger holds each source apart", await latest("beta"), .some(instant(1_767_225_720)))
        laws.expect("a source with no entries has no time", await latest("gamma"), .some(nil))

        let spelled: [Feed.Entry] = ["b", "B", "a-c", "ab", "a/b", "é", "z"].flatMap { (name: Swift.String) in
            ["x", "X", "x-1"].map { (id: Feed.Entry.ID) in
                Feed.Entry(id: id, source: Feed.Source.Name(name), time: instant(1_000), title: "spelled", author: "ada", address: nil)
            }
        }
        await laws.attempt("entries of names that differ in case and punctuation are recorded") { () throws(Feed.Refusal) in
            try await ledger.record(spelled)
        }
        var named: [Feed.Entry] = []
        var after = ordered.last?.position
        var steps = 0
        while steps <= spelled.count {
            steps += 1
            guard let page = await newest(after, 1) else { break }
            named += page.entries
            guard page.more, let last = page.entries.last else { break }
            after = last.position
        }
        laws.expect(
            "names and ids of one moment are ordered by code point, as positions are, and pages walk each once",
            named,
            spelled.sorted { $0.position > $1.position }
        )
        return laws.violations
    }
}

extension Feed.Laws {
    public static func violations(of source: Feed.Source, since: Time.Instant?, limit: Cardinal) async -> [SQL_Test_Support::Laws.Violation] {
        let laws = SQL_Test_Support::Laws.Collector()
        let read = await laws.attempt("the source is read") { () throws(Feed.Refusal) in try await source.entries(since: since, limit: limit) }
        guard let entries = read else { return laws.violations }
        laws.expect("a source gives no more entries than the limit", Cardinal(Swift.UInt(entries.count)) <= limit, true)
        laws.expect("a source gives no entry older than since", entries.allSatisfy { entry in since.map { entry.time >= $0 } ?? true }, true)
        return laws.violations
    }
}
