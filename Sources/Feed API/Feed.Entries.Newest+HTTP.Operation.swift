public import Feed
public import HTTP
import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON
import IETF_RFC_9110

extension Feed.Entries.Newest: HTTP.Operation {
    public static var route: HTTP.Route<Input> {
        .get
        "entries"
        HTTP.Query.Field<Feed.Position>.Optional("before")
        HTTP.Query.Field<Cardinal>("limit")
    }
}
