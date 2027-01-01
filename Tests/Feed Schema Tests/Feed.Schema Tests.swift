import Feed
import Feed_Schema
import File_System
import SQL
import SQL_Migrations
import SQL_Test_Support
import Standard_Library_Extensions_Test_Support
import Testing

@Suite(.hang) struct `Feed.Schema Tests` {
    @Test func `the lock names every migration in the order it runs, and none has changed since`() async throws {
        let root = Swift.String(#filePath).split(omittingEmptySubsequences: false) { $0 == "/" || $0 == "\\" }.dropLast(3).joined(separator: "/")
        let locked = Swift.String(decoding: try File(File.Path("\(root)/Sources/Feed Schema/Migrations.lock")).read.bytes(), as: Swift.UTF8.self)
        let migrator = Feed.Schema.migrator(for: SQL.Recording.self)
        let violations = try await SQL_Test_Support::Laws.violations(of: migrator, locked: locked)
        let lock = try await SQL_Test_Support::Laws.lock(of: migrator)
        #expect(violations.isEmpty, "Migrations.lock should read:\n\(lock)")
    }
}
