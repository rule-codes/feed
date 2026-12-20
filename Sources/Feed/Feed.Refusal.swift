public import Interface

extension Feed {
    public enum Refusal: Swift.String, Swift.Error, Swift.Hashable, Swift.Sendable {
        case unavailable
    }
}

extension Feed.Refusal: JSON.Coded {}

extension Feed.Refusal: Interface.Unimplemented.Carrier {
    public static func unimplemented(_ error: Interface.Unimplemented.Error) -> Self { .unavailable }
}
