# 6. Recordings are layers, and are shared with the Rust client

**Status:** accepted.

**Context.** A program that asks Jev is easier to test and cheaper to repeat if the answers are kept. The Rust client has a format for that: one file for each request, named after the SHA-256 of its body.

**Decision.**

- `Record(dir)` and `Replay(dir)` are layers of `http.Client`. The program that is tested doesn't know about them, and `ask_all` works through them too.
- The file names and the body of a request (`state`, `model`, `questions`, in this order) are those of the Rust client. The test uses the hash from its test.
- Only the body of an answer that succeeded is kept. There are no headers in the file, so neither the key nor a request id.
- `Replay` never falls back to the network. A request without a recording is `Setup`: nothing was sent.
- An answer that can't be written to disk is `Unexpected`, since any error that looks temporary would be retried and paid for again.

**Consequences.**

- Change a doc comment, the state or the model, and the recording no longer fits. That is intended: it was another question.
- We write the answer as it came. The Rust client removes the spaces first, so the files can differ in that, but both read both.
- A text that `std.json` escapes in another way than `serde_json` would get another name. For ordinary text there is no difference; for control characters nobody has compared.
