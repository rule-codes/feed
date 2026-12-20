# feed

Entries from any number of sources, held in one store and read as one feed, newest first. A source is anything that produces entries: a repository's commits, a blog, a log. The store holds general entries, not the source's own records; a client asks the source for the detail of an entry when it opens one.

## Layout

| Target | Holds |
| --- | --- |
| `Feed` | The values (`Feed.Entry`, `Feed.Position`, `Feed.Page`, `Feed.Refusal`, `Feed.Gathered`) and three contracts, each an `@Interface`: `Feed.Entries`, what a client may ask; `Feed.Ledger`, what the store must do; `Feed.Source`, what anything that produces entries answers. `Feed.gather(from:into:)` brings the sources' new entries into a ledger. |
| `Feed SQL` | The one table, `entries`, and its conditions: before a position, of a source, newest first. |
| `Feed Schema` | The one migrator, with `Migrations.lock`. |
| `Feed Store` | `Feed.Entries` and `Feed.Ledger` over any ISO 9075 database. |
| `Feed Test Support` | The laws of the store, as one function over any answer of the two contracts, and the entries they record. |

## The contracts

- An entry has an id, the name of its source, a time, a title, an author and an optional address (a URI). Its id names it in the whole feed.
- `Feed.Entries.newest(before:limit:)` answers a page of at most `limit` entries, newest first, and says whether more are left. Entries of every source are in one order: by time, then by id. The position of an entry is that pair, and the next page starts after the last entry's position.
- `Feed.Ledger.record(_:)` keeps entries. It may run twice with the same entries, and then holds each once. `Feed.Ledger.latest(of:)` is the time of the newest entry it holds of a source, or none.
- `Feed.Source.entries(since:limit:)` answers at most `limit` entries newer than `since`, or the newest when `since` is none.
- `Feed.gather(from:into:)` takes the sources by name and a ledger. It asks each source only for what is newer than the ledger holds of it, records each entry under the name of the source it came from, and goes on past a source that refuses; it names those in its answer.

## Laws

- An empty feed has no entries and no more; a ledger with no entries of a source holds no time of it.
- Every source is read in one order, newest first and then by id, each entry once and as it was given, also when the same entries were recorded twice.
- A bound past the feed gives every entry and says no more are left; a smaller bound gives the newest and says more are left; a bound of zero gives none and says more are left.
- The pages after each position walk every entry once, in order, also past two entries at the same moment; before the oldest entry there is nothing.
- The ledger holds the newest time of each source apart.
- The store keeps these laws on SQLite. One statement orders the entries of every source; an index on time and id serves it, and one on source and time serves the latest of a source.
- Gather asks a source for everything the first time, and afterwards only for what is newer than the ledger holds of it.
