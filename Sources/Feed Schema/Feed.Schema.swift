public import Feed
public import ISO_9075_3
public import SQL
import SQL_Macros
public import SQL_Migrations

extension Feed {
    public enum Schema {}
}

extension Feed.Schema {
    public static func migrator<Database: ISO.`9075`.`3`.Database>(
        for database: Database.Type = Database.self
    ) -> SQL.Migrator<Database> {
        var migrator = SQL.Migrator<Database>()
        migrator.register("Feed 1") { (connection: borrowing Database.Connection) throws(ISO.`9075`.`3`.Error) in
            _ = try connection.execute(
                #sql(
                    #"CREATE TABLE "entries" ("id" TEXT COLLATE \#(ISO.`9075`.`2`.Keyword.codePointCollation) NOT NULL, "source" TEXT COLLATE \#(ISO.`9075`.`2`.Keyword.codePointCollation) NOT NULL, "time" TIMESTAMP WITH TIME ZONE NOT NULL, "title" TEXT NOT NULL, "author" TEXT NOT NULL, "address" TEXT, PRIMARY KEY ("source", "id"))"#,
                    as: Void.self
                ).query
            )
            _ = try connection.execute(#sql(#"CREATE INDEX "entries_newest" ON "entries" ("time", "source", "id")"#, as: Void.self).query)
            _ = try connection.execute(#sql(#"CREATE INDEX "entries_source_newest" ON "entries" ("source", "time")"#, as: Void.self).query)
        }
        return migrator
    }
}

extension Feed.Schema {
    public static func install<Database: ISO.`9075`.`3`.Database>(_ database: Database) async throws(SQL.Migrator<Database>.Error) {
        try await migrator(for: Database.self).migrate(database)
    }
}
