# unicode-normalization

An independent implementation of Unicode Normalization, not in any way associated with or endorsed or sponsored by Unicode, Inc. (aka The Unicode Consortium).

Use this package when you need a string in one of the four Unicode normalization forms of UAX #15 (NFC, NFD, NFKC, NFKD), for example NFKC for stringprep or SASLprep.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/unicode-normalization", branch: "main")`
- `.product(name: "Unicode Normalization", package: "unicode-normalization")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `Unicode Normalization` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### Unicode_Normalization

- `Unicode.Normalization` (enum)
- `Unicode.Normalization.Form` (enum)
