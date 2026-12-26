# 8. Images, as far as they can be built without the API

**Status:** accepted, unverified. Neither TypeSafe's API nor its documentation could be reached when this was written. It follows section 8 of `docs/wire.md` and the Rust client.

**Decision.**

- `State.Pictured` is JSON with images. `Image.new` takes bytes, not a path, and tells PNG from JPEG by the first bytes. Reading files is up to the program.
- `Region` is the fourth kind of question, `box` on the wire, for a rubric and for a `Form`. Its confidence can be `null`, so it is an `Option`.
- The header `TypeSafe-Danger-Zone-Images` is added when a request needs it. Whether there is a `box` question is read from the questions, not searched for in the text: an option can be called "box" too.
- An image that neither the state nor a question mentions is refused before sending, as is a name used twice. The API would refuse them. If the state has `\u` escapes, a mention can't be seen by a plain search, and it is left to the API.
- Sizes in pixels are left to the API too. Our sources differ on the smallest one (256 or 280), and to read the size we would have to parse both formats.

**Consequences.** Images go as base64 in memory, a third larger than the file. The multipart form of the API isn't used. The seed's milestone 2 has to include one image before this can be called tested.
