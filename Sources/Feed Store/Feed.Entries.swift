public import Feed
import Feed_SQL
public import ISO_9075_Call_Level_Interface
import SQL

extension Feed.Entries {
    public init<Database: ISO.`9075`.Database>(_ database: @escaping @Sendable () async -> Database?) {
        self.init(database, narrowed: { () throws(Feed.Refusal) in nil })
    }

    public init<Database: ISO.`9075`.Database>(
        _ database: @escaping @Sendable () async -> Database?,
        within names: @escaping @Sendable () async throws(Feed.Refusal) -> [Feed.Source.Name]
    ) {
        self.init(database, narrowed: { () throws(Feed.Refusal) in try await names() })
    }

    init<Database: ISO.`9075`.Database>(
        _ database: @escaping @Sendable () async -> Database?,
        narrowed names: @escaping @Sendable () async throws(Feed.Refusal) -> [Feed.Source.Name]?
    ) {
        self.init(
            newest: { input throws(Feed.Refusal) in
                let names = try await names()
                guard let database = await database() else { throw .unavailable }
                let page = try await database.read(as: Feed.Refusal.self) { connection throws(ISO.`9075`.Error) in
                    try Feed.Entry.Record.all.within(names).fetch.page(
                        connection,
                        by: { ($0.time.desc(), $0.source.desc()) },
                        after: input.before.map { ($0.time, $0.source, $0.id) },
                        limit: input.limit
                    ).page
                }
                do throws(IETF.RFC.`3986`.Error) {
                    return Feed.Page(entries: try page.rows.map(Feed.Entry.init), more: page.more)
                } catch {
                    throw .unavailable
                }
            }
        )
    }
}
