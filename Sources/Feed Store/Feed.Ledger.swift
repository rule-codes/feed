public import Feed
import Feed_SQL
public import ISO_9075_Call_Level_Interface
import SQL

extension Feed.Ledger {
    public init<Database: ISO.`9075`.Database>(_ database: @escaping @Sendable () async -> Database?) {
        self.init(
            record: { input throws(Feed.Refusal) in
                guard !input.entries.isEmpty else { return }
                guard let database = await database() else { throw .unavailable }
                let records = input.entries.map(Feed.Entry.Record.init)
                try await database.write(as: Feed.Refusal.self) { connection throws(ISO.`9075`.Error) in
                    try Feed.Entry.Record.recording(records).execute(connection)
                }
            },
            latest: { input throws(Feed.Refusal) in
                guard let database = await database() else { throw .unavailable }
                return try await database.read(as: Feed.Refusal.self) { connection throws(ISO.`9075`.Error) in
                    let newest = try Feed.Entry.Record.all.of(input.source).select { $0.time.max() }.fetch.one(connection)
                    return newest.flatMap { $0 }
                }
            }
        )
    }
}
