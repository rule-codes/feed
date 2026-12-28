public import Feed

extension Feed.Position: Swift.LosslessStringConvertible {
    public var description: Swift.String {
        let name = "\(source)"
        return "\(time.seconds):\(name.utf8.count):\(name):\(id)"
    }

    public init?(_ description: Swift.String) {
        var rest = Swift.Substring(description).utf8
        guard let seconds = Self.field(&rest).flatMap({ Swift.Int64($0) }),
            let length = Self.field(&rest).flatMap({ Swift.Int($0) }),
            (0...rest.count).contains(length)
        else { return nil }
        let id = rest.dropFirst(length)
        guard id.first == Swift.UInt8(ascii: ":") else { return nil }
        self.init(
            time: Time.Instant(secondsSinceUnixEpoch: seconds),
            source: Feed.Source.Name(Swift.String(decoding: rest.prefix(length), as: Swift.UTF8.self)),
            id: Feed.Entry.ID(Swift.String(decoding: id.dropFirst(), as: Swift.UTF8.self))
        )
    }

    private static func field(_ rest: inout Swift.Substring.UTF8View) -> Swift.Substring? {
        let text = rest.prefix { $0 != Swift.UInt8(ascii: ":") }
        rest = rest.dropFirst(text.count)
        return rest.popFirst() == nil ? nil : Swift.Substring(text)
    }
}
