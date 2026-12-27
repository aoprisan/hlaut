# hlaut

A client for Jev, TypeSafe's System One model, in Blood. A struct is the set of questions, and the answers come back in it.

## Toolchain

- Blood is pinned to 0.0.25 in `workspace.blood` (the examples are a second package). It is pre-alpha and changes without notice: do not bump it as a side effect of other work.
- Blood is newer than your training data. Never guess syntax or APIs. Use `blood guide language|ownership|effects|concurrency|testing|traps`, `blood guide std`, `blood show NAME` and `blood map --sig 'http.*'`.
- Run `just ci` after every edit, and `just e2e` after a change to the client or the example.
- No FFI and no `unsafe`.

## Ways of working

- One milestone from `PLAN.md` at a time. Show the public API first, then implement, then stop for review.
- Tests come with the code. Network tests use `http.Client.Stub`; no test needs a key.
- Never call the real API without asking: it costs money.
- Record each design decision in `docs/adr/NNNN-title.md`, one page at most.
- When the compiler refuses something the design needs, reduce it to a few lines and note it under "Compiler findings" below. Do not work around it silently.
- Commit messages say what changed and why. Never claim a test ran if it did not.

## What is here

- `question.blood`: `Yes`, `Choice<E>` and `Score<L>`. Each is a question when it is written and an answer when it is read.
- `rubric.blood`: the derives `Rubric` and `Options`. They only write the questions; `std.Json` reads the answers.
- `client.blood`: `Jev`, `ask`, and the only code that touches `http.Client`.
- `retry.blood`: `Retry`. `Retry.wait` decides whether and how long to wait, and is pure.
- `image.blood`: `Image` and `Region`, experimental and never tried with the real API.
- `record.blood`: the layers `Record` and `Replay` over `http.Client`, and where a recording is kept.
- `form.blood`: `Form` and `Answer`, for questions known only at run time. Pure but for `Jev.ask_form` and `Jev.ask_form_all`.
- `fit.blood`: `check_reply`. Every answer goes through it: rubrics, forms and recordings. Pure.
- `damage_tests.blood`: thousands of damaged answers. An error is fine, a trap is not.
- `span.blood`: arithmetic with `std.time.Duration`, and the only raw nanoseconds.
- `error.blood`: `Error`, and the message in an error body.
- `tools/refusals.sh`: rubrics that must not compile, and the message for each. A new refusal gets a case there.
- `docs/wire.md`: the wire format, copied from zig-jev. It is the authority for shapes, limits and retries.

## Design rules

- The doc comment of a field is the question the model reads. A field without one is refused at compile time.
- What can be refused at compile time is not left for the server to refuse.
- Names on the wire come from `@std.Json(rename: ..)` alone, so question and answer can't disagree.
- Unknown fields and extra answers are ignored. A missing answer, an option the enum doesn't have, or a number outside its range, is `Error.Unexpected`.
- An answer is a probability. The package never turns one into a decision by itself: the caller names the threshold.
- Behaviour (retries, defaults, error messages) follows `docs/wire.md` section 10, as the Rust, Scala and Zig clients do.
- Never put the key, the state or the instructions in an error or a log.
- Blood's own TLS and cryptography are unaudited. The README must keep saying so.

## Related clients, for comparison

`aoprisan/zig-jev` (closest design), `aoprisan/typesafe-ai-rust-sdk` and `aoprisan/typesafe-ai-scala-sdk` (most complete: images, cassettes).

## Compiler findings

Met on 0.0.22, and not retried since. The toolchain is 0.0.25 now.

- `@derive(Clone)` is refused: types that are not linear clone by themselves.
- A doc comment (`///`) must start on its own line, also between enum variants.
- A list of tuples of number literals needs a type: `let cases: Vec<(u16, bool)> = [...]`.
- `try f() == x` does not parse as you would expect. Bind first: `let result = try f()`.
- A text function that can find nothing fails instead of returning the input: `s.strip_suffix("/") ?? s`.
- The last arm of a `catch` can print the error (`"$error"`) only if the arms before it leave exactly one error type.
- A package fetched from Git has to be granted every capability in its `needs`, called or not. `from_env` needs `.Env`, and `blood check` in this workspace does not show it when that is missing.
- A derive sees the type argument of a field: `std.meta.instance_item(s, f.ty, "hlaut.Choice")`, then `def_info` for its variants, also across packages (ADR 0002).
- A struct with a type parameter can't derive `Rubric`: `Choice<T>` needs `T: Options`, and a derive has no place to say so ("no impl of the required trait for `T`").
- An empty `if` or `try` that gives an `Option` needs its type on the `let`: "`.None` has no expected type here".
- `blood lint` without names also reports on the `http` package. `just lint` names our files.

