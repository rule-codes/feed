public import Feed
public import ISO_9075_3
public import SQL
public import SQL_Interface

extension Feed.Ledger: SQL.Interface {
    public init<Database: ISO.`9075`.`3`.Database>(_ database: @escaping @Sendable () async -> Database?) {
        self.init(over: SQL.Awaited(database))
    }
}
