public import Feed
import Feed_SQL
public import ISO_9075_3
public import SQL
public import SQL_Interface

extension Feed.Entries.Newest: SQL.Coordinating {
    public static func answer(
        _ asked: Input,
        over database: some ISO.`9075`.`3`.Database,
        in narrowed: Feed.Entries.Context
    ) async throws(Feed.Refusal) -> Feed.Page {
        let names = try await narrowed?()
        let page = try await database.read(as: Feed.Refusal.self) { connection throws(ISO.`9075`.`3`.Error) in
            try Feed.Entry.Record.all.within(names).fetch.page(
                connection,
                by: { ($0.time.desc(), $0.source.desc()) },
                after: asked.before.map { ($0.time, $0.source, $0.id) },
                limit: asked.limit
            ).page
        }
        do throws(SQL.Unreadable) {
            return Feed.Page(entries: try page.rows.map { row throws(SQL.Unreadable) in try row.value() }, more: page.more)
        } catch {
            throw .unavailable
        }
    }
}
