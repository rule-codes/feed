public import Feed
import Feed_SQL
public import ISO_9075_Call_Level_Interface
public import SQL
public import SQL_Interface

extension Feed.Entries.Newest: SQL.Coordinating {
    public static func answer(
        _ asked: Input,
        over database: some ISO.`9075`.Database,
        in narrowed: Feed.Entries.Context
    ) async throws(Feed.Refusal) -> Feed.Page {
        let names = try await narrowed()
        let page = try await database.read(as: Feed.Refusal.self) { connection throws(ISO.`9075`.Error) in
            try Feed.Entry.Record.all.within(names).fetch.page(
                connection,
                by: { ($0.time.desc(), $0.source.desc()) },
                after: asked.before.map { ($0.time, $0.source, $0.id) },
                limit: asked.limit
            ).page
        }
        do throws(IETF.RFC.`3986`.Error) {
            return Feed.Page(entries: try page.rows.map(Feed.Entry.init), more: page.more)
        } catch {
            throw .unavailable
        }
    }
}
