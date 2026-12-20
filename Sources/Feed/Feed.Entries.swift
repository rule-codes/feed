public import Interface
import JSON_Macros
import JSON_Time

extension Feed {
    @Interface(inputConformances: ["Swift.Equatable", "Swift.Sendable", "JSON.Coded"], inputAttributes: "@Coded")
    public struct Entries: Entries.Interface, Sendable {
        public protocol Interface {
            func newest(before: Feed.Position?, limit: Cardinal) async throws(Feed.Refusal) -> Feed.Page
        }
    }
}
