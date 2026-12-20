import Feed
import Feed_HTML
import Feed_Test_Support
import Feed_View
import HTML
import Testing

@Suite struct `HTML Tests` {
    @Test func `the screen is drawn with each entry and the mark of older entries`() throws {
        let html = try String(Feed.Screen(Feed.Page(entries: Feed.Laws.entries, more: true)))
        #expect(html.contains("first"))
        #expect(html.contains(#"href="https://example.com/a1""#))
        #expect(html.contains("grace"))
        #expect(html.contains("beta"))
        #expect(html.contains(#"datetime="2026-01-01T00:00:00"#))
        #expect(html.contains("Older entries are left."))
        let last = try String(Feed.Screen(Feed.Page(entries: [], more: false)))
        #expect(!last.contains("Older entries are left."))
    }
}
