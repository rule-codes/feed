public import Feed
public import ISO_9075_3
public import SQL

extension Feed.Refusal: SQL.Failure {
    public init(_ error: ISO.`9075`.`3`.Error) {
        self = .unavailable
    }
}
