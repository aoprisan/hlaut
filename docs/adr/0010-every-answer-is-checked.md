# 10. Every answer is checked

**Status:** accepted.

**Context.** A program acts on these numbers. A review before 0.1.0 showed that a gateway which sends percent (`"noul": 98`) made `is_yes(0.99)` true, that a rubric and a form refused different things, and that a recording could hold an answer that never fits.

**Decision.**

- `check_reply` in `fit.blood` compares the body with the questions that were sent. `read_reply`, `Form.read` and `Record` all use it.
- The body is one JSON object. Each question has an answer of its own kind. A choice is one of the options. Probabilities, confidences and edges are from 0 to 1, and a score is from 0 to the last level, with 0.001 of room for rounding.
- `usage` is never a reason to lose an answer that was paid for. Its counts are `Option<u64>`, and what isn't a count is `.None`.
- A question in a rubric can't have a default value. It would stand for a missing answer.
- A state in JSON has to be one object, array or text. Anything else could add fields to the request.
- An error body without a message we know is reported by its status and its `type`, since the rest can repeat the state. So is one that only looks like JSON.
- Two answers, or two fields of an answer, with one name are refused, as `std.Json` does.

**Consequences.**

- This is stricter than the Rust client, which doesn't check ranges. If the API ever sends something outside them on purpose, `fit.blood` is the place to change.
- We don't check that probabilities add up to 1, or that they name every option.
- The body is read twice. Next to a request over the network that is nothing.
