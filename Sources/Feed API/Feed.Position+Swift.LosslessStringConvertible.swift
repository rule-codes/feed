public import Feed

extension Feed.Position: Swift.LosslessStringConvertible {
    public var description: Swift.String {
        let name = "\(source)"
        return "\(time.seconds):\(name.utf8.count):\(name):\(id)"
    }

    public init?(_ description: Swift.String) {
        var rest = Swift.Substring(description)
        guard let seconds = Self.field(&rest).flatMap({ Swift.Int64($0) }),
            let length = Self.field(&rest).flatMap({ Swift.Int($0) }),
            length >= 0
        else { return nil }
        let bytes = Swift.Array(rest.utf8)
        guard bytes.count > length, bytes[length] == Swift.UInt8(ascii: ":") else { return nil }
        self.init(
            time: Time.Instant(secondsSinceUnixEpoch: seconds),
            source: Feed.Source.Name(Swift.String(decoding: bytes[..<length], as: Swift.UTF8.self)),
            id: Feed.Entry.ID(Swift.String(decoding: bytes[(length + 1)...], as: Swift.UTF8.self))
        )
    }

    private static func field(_ rest: inout Swift.Substring) -> Swift.Substring? {
        guard let colon = rest.firstIndex(of: ":") else { return nil }
        defer { rest = rest[rest.index(after: colon)...] }
        return rest[..<colon]
    }
}
