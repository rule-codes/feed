public import Feed
public import SQL
import SQL_Macros

extension Feed.Entry {
    @Table("entries")
    public struct Record: SQL::SQL.Table, Swift.Sendable {
        public let id: Feed.Entry.ID
        public let source: Feed.Source.Name
        public let time: Time.Instant
        public let title: Swift.String
        public let author: Swift.String
        public let address: Swift.String?
    }
}

extension Feed.Entry.Record {
    package init(_ entry: Feed.Entry) {
        self.init(
            id: entry.id,
            source: entry.source,
            time: entry.time,
            title: entry.title,
            author: entry.author,
            address: entry.address?.value
        )
    }
}

extension Feed.Entry {
    package init(_ record: Record) throws(IETF.RFC.`3986`.Error) {
        self.init(
            id: record.id,
            source: record.source,
            time: record.time,
            title: record.title,
            author: record.author,
            address: try record.address.map { address throws(IETF.RFC.`3986`.Error) in try IETF.RFC.`3986`.URI(address) }
        )
    }
}

extension SQL.Where where From == Feed.Entry.Record {
    package func before(_ position: Feed.Position?) -> Self {
        self.where {
            if let position {
                $0.time <= position.time
                    && ($0.time < position.time || $0.source < position.source
                        || ($0.source.eq(position.source) && $0.id < position.id))
            }
        }
    }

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

    package func newest() -> SQL.SelectOf<From> {
        self.order { ($0.time.desc(), $0.source.desc(), $0.id.desc()) }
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
