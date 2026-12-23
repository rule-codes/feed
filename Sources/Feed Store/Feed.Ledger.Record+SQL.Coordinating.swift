public import Feed
import Feed_SQL
public import ISO_9075_Call_Level_Interface
public import SQL
public import SQL_Interface

extension Feed.Ledger.Record: SQL.Coordinating {
    public static func answer(
        _ asked: Input,
        over database: some ISO.`9075`.Database,
        in _: Void
    ) async throws(Feed.Refusal) {
        guard !asked.entries.isEmpty else { return }
        let records = asked.entries.map(Feed.Entry.Record.init)
        try await database.write(as: Feed.Refusal.self) { connection throws(ISO.`9075`.Error) in
            try Feed.Entry.Record.recording(records).execute(connection)
        }
    }
}
