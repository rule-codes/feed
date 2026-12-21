# feed

Entries from any number of sources, held in one store and read as one feed, newest first. A source is anything that produces entries: a repository's commits, a blog, a log. The store holds general entries, not the source's own records; a client asks the source for the detail of an entry when it opens one.

## Layout

| Target | Holds |
| --- | --- |
| `Feed` | The values (`Feed.Entry`, `Feed.Position`, `Feed.Page`, `Feed.Refusal`, `Feed.Gathered`) and three contracts, each an `@Interface`: `Feed.Entries`, what a client may ask; `Feed.Ledger`, what the store must do; `Feed.Source`, what anything that produces entries answers. `Feed.gather(from:into:)` brings the sources' new entries into a ledger. |
| `Feed SQL` | The one table, `entries`, and its conditions: before a position, of a source, newest first. |
| `Feed Schema` | The one migrator, with `Migrations.lock`. |
| `Feed Store` | `Feed.Entries` and `Feed.Ledger` over any ISO 9075 database; `Feed.Entries` also narrowed to the sources within some names. |
| `Feed API` | Each operation of `Feed.Entries` as its one HTTP route (`GET /entries?before=<position>&limit=<n>`), its router and its failure. A position is written as the seconds of its time, the length in bytes of its source's name, the name and its id, each after a colon. |
| `Feed View` | `Feed.Screen`: the screen of a page of entries as one value built from the core values. Per row its title, source, author and time (and where it opens); and whether older entries are left. |
| `Feed HTML` | Draws `Feed.Screen` as HTML: an ordered list of articles, the time as a `<time>` element, and a mark when older entries are left. |
| `Feed Test Support` | The laws of the store, as one function over any answer of the two contracts, and the entries they record. |

## The contracts

- An entry has an id (`Feed.Entry.ID`), the name of its source (`Feed.Source.Name`), a time, a title, an author and an optional address (a URI). Its source and its id together name it in the whole feed: the same id from two sources is two entries.
- `Feed.Entries.newest(before:limit:)` answers a page of at most `limit` entries, newest first, and says whether more are left. Entries of every source are in one order: by time, then by source, then by id. The position of an entry is that triple, and the next page starts after the last entry's position.
- `Feed.Entries` over a database, narrowed `within` names, answers only the entries of a source that is one of those names or lies under one (its name, a slash and more). The names are asked at each call, so a client's narrowing follows what it holds now. A repository's source lies under its owner's name (`Feed.Source.name(of:)`, in `Feed Git`).
- `Feed.Ledger.record(_:)` keeps entries. It may run twice with the same entries, and then holds each once, one per source and id. `Feed.Ledger.latest(of:)` is the time of the newest entry it holds of a source, or none.
- `Feed.Source.entries(since:limit:)` answers at most `limit` entries not older than `since` (those at `since` included), or the newest when `since` is none.
- `Feed.gather(from:into:)` takes the sources by name and a ledger. It asks each source only for what is not older than the ledger holds of it, records every entry the source gives (those at that moment included, since recording holds each once; `recorded` counts the entries given), under the name of the source it came from, and goes on past a source that refuses; it names those in its answer.
- `Feed.gather(ofOwners:hosting:into:)`, in `Feed Git`, takes owners and a `Git.Hosting`: it gathers the sources of every owner it can read and names an owner it cannot read in `refused`, as it names a refused source.

## Laws

- An empty feed has no entries and no more; a ledger with no entries of a source holds no time of it.
- Every source is read in one order, newest first, then by source, then by id, each entry once and as it was given, also when the same entries were recorded twice.
- A bound past the feed gives every entry and says no more are left; a smaller bound gives the newest and says more are left; a bound of zero gives none and says more are left.
- The pages after each position walk every entry once, in order, also past two entries at the same moment; before the oldest entry there is nothing.
- The ledger holds the newest time of each source apart.
- A feed within names gives the entries of those sources and of the sources under them, and no others; within no name it gives none.
- The store keeps these laws on SQLite. One statement orders the entries of every source; an index on time, source and id serves it, and one on source and time serves the latest of a source.
- Gather asks a source for everything the first time, and afterwards only for what is not older than the ledger holds of it; an entry that arrives later with the newest time the ledger holds is recorded too.
- The same id from two sources gives two entries, and recording both twice keeps two.
- Every call sent through the in-process transport equals the store's answer called directly; each call reads back from its one HTTP form.
- The screen shows each entry's title, source, author and time, and says whether older entries are left.
