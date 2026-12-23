public import Feed
public import ISO_9075_Call_Level_Interface
public import SQL
public import SQL_Interface

extension Feed.Entries: SQL.Interface {
    public typealias Context = @Sendable () async throws(Feed.Refusal) -> [Feed.Source.Name]?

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
        narrowed names: @escaping Context
    ) {
        self.init(over: SQL.Awaited(database), in: { names })
    }
}
