public import Feed
import Optic
public import SQL
import SQL_Macros

extension Feed.Entry {
    @Table("entries")
    @Mapped(Feed.Entry.self)
    public struct Record: SQL::SQL.Table, Swift.Sendable {
        public let id: Feed.Entry.ID
        public let source: Feed.Source.Name
        public let time: Time.Instant
        public let title: Swift.String
        public let author: Swift.String
        @Convert(IETF.RFC.`3986`.URI.column) public let address: Swift.String?
    }
}

extension Feed.Entry.Record.Definition {
    public func isWithin(_ name: some SQL.Query.Expression<Swift.String>) -> some SQL.Query.Expression<Swift.Bool> {
        let own = SQL.Expression(source.fragment, as: Swift.String.self)
        let under = SQL.Expression("\(name) || '/'", as: Swift.String.self)
        return SQL.Expression(own.eq(name) || own.substr(1, under.length()).eq(under))
    }
}

extension SQL.Where where From == Feed.Entry.Record {
    package func of(_ source: Feed.Source.Name) -> Self {
        self.where { $0.source.eq(source) }
    }
}

extension Feed.Entry.Record {
    package static func recording(_ records: [Self]) -> SQL.InsertOf<Self> {
        Self.insert {
            records
        } existing: {
            ($0.source, $0.id)
        }
    }
}

extension Feed.Entry.Record: Swift.Equatable {}
extension Feed.Entry.Record: Swift.Hashable {}
