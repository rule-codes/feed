public import Feed
public import HTTP
public import HTTP_Router
public import HTTP_Router_Interface
public import HTTP_Router_JSON

extension Feed.Refusal: HTTP.Failure {
    public static func unreachable(_ error: any Swift.Error) -> Self { .unavailable }

    public static func unreadable(_ error: HTTP.Router.Error) -> Self { .unavailable }
}
