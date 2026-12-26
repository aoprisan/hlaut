# 2. Limits are checked where the question is

**Status:** accepted.

**Context.** The API takes 1 to 255 options for a `choice` and 1 to 10 levels for a `score` (`docs/wire.md` section 6). `derive_options` sees only the enum, not what it is used for, so it could refuse only what is too much for both.

A derive can see more than we assumed. For a field `q: Score<Mood>`, `std.meta.instance_item(s, f.ty, "hlaut.Score")` gives `Mood`, and `std.meta.def_info` its variants, also when the enum is in another package.

**Decision.** `derive_rubric` counts the variants and refuses the field. `derive_options` keeps only what holds for both: at least one variant, and no fields. There is no check at run time.

**Consequences.**

- The message names the field, the enum, the count and the limit: ``which: `Many` has 11 variants, but the API takes at most 10 levels``.
- One enum can be an option list in one rubric and be refused as a scale in another.
- Not covered: an `impl Options` written by hand that lists more than its enum has. The server refuses that with a 400.
- The documentation says a score "should have at least two" levels. One is allowed by the API, so it is allowed here.
- `tools/refusals.sh` keeps the messages under test, as part of `just ci`.
