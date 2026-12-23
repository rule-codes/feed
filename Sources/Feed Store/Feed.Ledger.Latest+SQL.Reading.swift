public import Feed
import Feed_SQL
public import ISO_9075_Call_Level_Interface
public import SQL
public import SQL_Interface

extension Feed.Ledger.Latest: SQL.Reading {
    public static func answer(
        _ asked: Input,
        _ connection: borrowing some SQL.Connection,
        in _: Void
    ) throws(ISO.`9075`.Error) -> Time.Instant? {
        let newest = try Feed.Entry.Record.all.of(asked.source).select { $0.time.max() }.fetch.one(connection)
        return newest.flatMap { $0 }
    }
}
