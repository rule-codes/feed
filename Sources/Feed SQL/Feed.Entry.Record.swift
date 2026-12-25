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

extension SQL.Where where From == Feed.Entry.Record {
    package func within(_ names: [Feed.Source.Name]?) -> Self {
        self.where { entry in
            if let names {
                names.reduce(SQL.Expression<Swift.Bool>("(1 = 0)", as: Swift.Bool.self)) { any, name in
                    SQL.Expression(
                        any || entry.source.eq(name)
                            || SQL.Expression(entry.source.fragment, as: Swift.String.self).hasPrefix("\(name)/")
                    )
                }
            }
        }
    }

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
