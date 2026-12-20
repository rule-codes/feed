public import Feed
import Feed_SQL
public import ISO_9075_Call_Level_Interface
import SQL

extension Feed.Entries {
    public init<Database: ISO.`9075`.Database>(_ database: @escaping @Sendable () async -> Database?) {
        self.init(
            newest: { input throws(Feed.Refusal) in
                guard let database = await database() else { throw .unavailable }
                let page = try await database.read(as: Feed.Refusal.self) { connection throws(ISO.`9075`.Error) in
                    try Feed.Entry.Record.all.before(input.before).newest().fetch.page(connection, limit: input.limit)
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
