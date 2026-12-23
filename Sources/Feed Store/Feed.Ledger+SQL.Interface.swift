public import Feed
public import ISO_9075_Call_Level_Interface
public import SQL
public import SQL_Interface

extension Feed.Ledger: SQL.Interface {
    public init<Database: ISO.`9075`.Database>(_ database: @escaping @Sendable () async -> Database?) {
        self.init(over: SQL.Awaited(database))
    }
}
