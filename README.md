# feed

Dated entries from many sources in one order: record them once, read the newest first

Class: composition.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €1,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/feed", branch: "main")`
- `.product(name: "Feed", package: "feed")`
- `.product(name: "Feed SQL", package: "feed")`
- `.product(name: "Feed Schema", package: "feed")`
- `.product(name: "Feed Store", package: "feed")`
- `.product(name: "Feed API", package: "feed")`
- `.product(name: "Feed View", package: "feed")`
- `.product(name: "Feed HTML", package: "feed")`
- `.product(name: "Feed Git", package: "feed")`, which needs `traits: ["Git"]` on the `.package` line
- `.product(name: "Feed Test Support", package: "feed")`

Module `Async` here has the same name as the one of vapor/core; to use both, write:

`.product(name: "Async", package: "core", moduleAliases: ["Async": "VaporAsync"])`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `HTTP` here has the same name as the one of Zewo/zewo, and no alias is known to build both into one app.

Module `Lazy` here has the same name as the one of guillermomuntaner/Burritos; to use both, write:

`.product(name: "Burritos", package: "Burritos", moduleAliases: ["Lazy": "BurritosLazy"])`

Module `Path` here has the same name as the one of mxcl/path.swift; to use both, write:

`.product(name: "Path", package: "path.swift", moduleAliases: ["Path": "MXPath"])`

Module `Path` here has the same name as the one of mxcl/swift-sh, and no alias is known to build both into one app.

Module `Storage` here has the same name as the one of supabase/supabase-swift; to use both, write:

`.product(name: "Storage", package: "supabase-swift", moduleAliases: ["Storage": "SupabaseStorage"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Feed` (library)
- `Feed SQL` (library)
- `Feed Schema` (library)
- `Feed Store` (library)
- `Feed API` (library)
- `Feed View` (library)
- `Feed HTML` (library)
- `Feed Git` (library)
- `Feed Test Support` (library)

## Traits

- `Git`

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Feed

- `Feed` (enum)
- `Feed.Entries` (struct)
- `Feed.Entries.Interface` (protocol)
- `Feed.Entry` (struct)
- `Feed.Entry.ID` (typealias)
- `Feed.Gathered` (struct)
- `Feed.Ledger` (struct)
- `Feed.Ledger.Interface` (protocol)
- `Feed.Page` (struct)
- `Feed.Position` (struct)
- `Feed.Refusal` (enum)
- `Feed.Source` (struct)
- `Feed.Source.Interface` (protocol)
- `Feed.Source.Name` (typealias)

### Feed_SQL

- `Feed.Entry.Record` (struct)

### Feed_Schema

- `Feed.Schema` (enum)

### Feed_Store

- `Feed.Entries.Context` (typealias)

### Feed_Test_Support

- `Feed.Laws` (enum)

### Feed_View

- `Feed.Screen` (struct)
- `Feed.Screen.Row` (struct)

## Operations

### `Feed.Entries`

- `newest(before:limit:)`: `GET /`

### `Feed.Ledger`

- `record(_:)`
- `latest(of:)`

### `Feed.Source`

- `entries(since:limit:)`

## Laws

- `Feed.Laws.violations(of:and:)`
