public import Feed
public import ISO_9075_Call_Level_Interface
public import SQL

extension Feed.Refusal: SQL.Failure {
    public init(_ error: ISO.`9075`.Error) {
        self = .unavailable
    }
}
