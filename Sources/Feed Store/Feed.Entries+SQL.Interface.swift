public import Feed
public import Feed_SQL
public import ISO_9075_3
public import SQL
public import SQL_Interface

extension Feed.Entries: SQL.Interface {
    public typealias Context = SQL.Where<Feed.Entry.Record>

    public init<Database: ISO.`9075`.`3`.Database>(_ database: @escaping @Sendable () async -> Database?) {
        self.init(over: SQL.Awaited(database), in: { Feed.Entry.Record.all })
    }

    public init<Database: ISO.`9075`.`3`.Database>(
        _ database: @escaping @Sendable () async -> Database?,
        within entries: SQL.Where<Feed.Entry.Record>
    ) {
        self.init(over: SQL.Awaited(database), in: { entries })
    }
}
