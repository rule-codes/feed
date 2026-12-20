import Feed
import Feed_Test_Support
import Feed_View
import Testing

@Suite struct `Feed.Screen Tests` {
    @Test func `the screen shows each entry's title, source, author and time, and whether older entries are left`() {
        let page = Feed.Page(entries: Feed.Laws.entries, more: true)
        let screen = Feed.Screen(page)
        #expect(screen.older)
        #expect(screen.rows.map(\.title) == Feed.Laws.entries.map(\.title))
        #expect(screen.rows.map(\.source) == Feed.Laws.entries.map(\.source))
        #expect(screen.rows.map(\.author) == Feed.Laws.entries.map(\.author))
        #expect(screen.rows.map(\.time) == Feed.Laws.entries.map(\.time))
        #expect(!Feed.Screen(Feed.Page(entries: [], more: false)).older)
    }
}
