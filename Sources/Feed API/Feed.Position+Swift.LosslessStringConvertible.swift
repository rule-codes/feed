public import Feed

extension Feed.Position: Swift.LosslessStringConvertible {
    public var description: Swift.String { "\(time.seconds):\(id)" }

    public init?(_ description: Swift.String) {
        guard let colon = description.firstIndex(of: ":"),
            let seconds = Swift.Int64(description[..<colon])
        else { return nil }
        self.init(
            time: Time.Instant(secondsSinceUnixEpoch: seconds),
            id: Swift.String(description[description.index(after: colon)...])
        )
    }
}
