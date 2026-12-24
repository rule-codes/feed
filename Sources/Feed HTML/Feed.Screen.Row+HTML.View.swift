public import Feed
public import Feed_View
public import HTML
import IETF_RFC_3339

extension Feed.Screen.Row {
    var stamp: Swift.String? {
        do throws(IETF.RFC.`3339`.DateTime.Error) {
            return try IETF.RFC.`3339`.DateTime(time).description
        } catch {
            return nil
        }
    }
}

extension Feed.Screen.Row: HTML.View {
    public var body: some HTML.View {
        HTML.li {
            HTML.article {
                HTML.h2 {
                    if let address {
                        HTML.a(href: .init(value: address.description)) { title }
                    } else {
                        title
                    }
                }
                HTML.p {
                    HTML.span { "\(source)" }.class("source")
                    " · "
                    HTML.span { author }.class("author")
                    if let stamp {
                        " · "
                        HTML.time { stamp }.attribute("datetime", stamp)
                    }
                }
            }
        }
    }
}
