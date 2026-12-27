public import Feed

extension Feed.Position: Swift.LosslessStringConvertible {
    public var description: Swift.String {
        let name = "\(source)"
        return "\(time.seconds):\(name.utf8.count):\(name):\(id)"
    }

    public init?(_ description: Swift.String) {
        let fields = description.utf8.split(separator: Swift.UInt8(ascii: ":"), maxSplits: 2, omittingEmptySubsequences: false)
        guard fields.count == 3,
            let seconds = Swift.Int64(Swift.Substring(fields[0])),
            let length = Swift.Int(Swift.Substring(fields[1])),
            (0...fields[2].count).contains(length)
        else { return nil }
        let id = fields[2].dropFirst(length)
        guard id.first == Swift.UInt8(ascii: ":") else { return nil }
        self.init(
            time: Time.Instant(secondsSinceUnixEpoch: seconds),
            source: Feed.Source.Name(Swift.String(decoding: fields[2].prefix(length), as: Swift.UTF8.self)),
            id: Feed.Entry.ID(Swift.String(decoding: id.dropFirst(), as: Swift.UTF8.self))
        )
    }
}
