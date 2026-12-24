import Feed
import Feed_HTML
import Feed_Test_Support
import Feed_View
import HTML
import Testing
import Time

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

    @Test func `an entry outside the years 0000 to 9999 is drawn without a time`() throws {
        let row = Feed.Screen.Row(
            id: "a1",
            title: "first",
            source: "alpha",
            author: "ada",
            time: Time.Instant(secondsSinceUnixEpoch: 253_402_300_800),
            address: nil
        )
        let html = try String(Feed.Screen(rows: [row], older: false))
        #expect(html.contains("first"))
        #expect(!html.contains("<time"))
        #expect(!html.contains("datetime"))
    }
}
