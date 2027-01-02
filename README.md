# google-protocol-buffers

Not affiliated with or endorsed by Google.

The wire format of Protocol Buffers, messages by their schema, their text format and their JSON mapping (ProtoJSON).

A bare integer in JSON is read exactly, also above 2^53, where the ProtoJSON document says a reader should round it to a double.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/google-protocol-buffers", branch: "main")`
- `.product(name: "Google Protocol Buffers", package: "google-protocol-buffers")`

## Products

- `Google Protocol Buffers` (library)
- `Google Protocol Buffers JSON` (library)
- `Google Protocol Buffers Form` (library): `Duration` and `FieldMask` as form values, which needs `traits: ["Form"]`
- `Google Protocol Buffers Text Format` (library)

## Traits

- `JSON`: `Duration` and `FieldMask` are JSON strings over json (in `Google Protocol Buffers JSON`)
- `Form`

## Text format

`Google.ProtocolBuffers.Message(text:as:in:)` reads the [Text Format Language](https://protobuf.dev/reference/protobuf/textformat-spec/), and `text(in:layout:)` writes it, on several lines or on one.

- Unknown fields are written by number. Reading refuses them unless the caller passes `unknown: .allow`, which discards those the schema does not have.
- An `Any` is written in its expanded form when the schema given to `text(in:)` holds its type.
- A `\u` or `\U` escape that names a surrogate is refused.
- An error states its line and its column, the column counted in bytes.

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27
