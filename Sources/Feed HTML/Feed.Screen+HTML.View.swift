public import Feed
public import Feed_View
public import HTML

extension Feed.Screen: HTML.View {
    public var body: some HTML.View {
        HTML.div {
            HTML.ol {
                HTML.ForEach(rows, id: \.position) { row in row }
            }
            if older {
                HTML.p { "Older entries are left." }.class("older")
            }
        }
        .class("feed")
    }
}
