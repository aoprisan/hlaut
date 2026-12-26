# Plan

Everything is built. What is open needs a key or a decision: the rest of milestone 2, and the lists of milestone 9.

1. **Compile-time limits.** Done: ADR 0002 and 0003. A `Score` takes 1 to 10 levels, a `Choice` 1 to 255 options. Today `derive_options` refuses more than 255 for both, because it can't see which one the enum is for. Find out whether `derive_rubric` can count the variants of a field's type argument (`std.meta.ty_node`, `def_info`). If not, check at run time, before sending, and write an ADR. Put the refusals under test: `blood check` on a bad file must fail with the message we expect.
   Also decide whether `Yes` should take described outcomes (`criteria.true` / `criteria.false`), and how to write them.
2. **Live check.** In part: `just models`, `just example` and `just battery` worked with the real API on 2026-12-26. Open: `just photo`, and one request that must fail. Ask first. The task was: run `just models`, `just example`, `just battery` and `just photo` with a key, once per question kind, and one request that must fail. Correct `docs/wire.md` if the API says otherwise.
3. **Retries.** Done: ADR 0004. `docs/wire.md` section 10: 2 retries, 0.5 s to 5 s with 25% subtractive jitter, `retry-after-ms` then `retry-after`, 30 s in all, `X-TypeSafe-Retry-Count`. The arithmetic is a pure function of the attempt, the hint, the elapsed time and a random number. `http.execute_with_retry` doesn't retry POST by default and doesn't list 529, so check whether it can be used at all before writing our own. Test with `std.sys.Clock` simulated: no real waiting.
4. **Many at once.** Done: ADR 0005. `ask_all<T>(states)` over `http.Client.execute_all`, one `Result` per state, in order. Measure it on a local server.
5. **Record and replay.** Done: ADR 0006. A layer over `http.Client` that saves responses to a file and plays them back, as the Rust and Scala clients do. Never save the key.
6. **Questions known only at run time.** Done: ADR 0007. An untyped request and reply, for a rubric that comes from a file.
7. **Images and `box`.** Built but never tried with the API: ADR 0008. `docs/wire.md` section 8. Experimental in the API, so mark it so here.
8. **Hardening.** Done: ADR 0010. The code was reviewed for what a broken server, a broken gateway or odd input can do to a program.
9. **Release.** README, example and changelog are done, for the tag `v0.1.0`. What milestone 2 finds goes in `v0.1.1`; the lists wait for it. The task was: README, a second example (review a battery dispatch plan, as in zig-jev), `CHANGELOG.md`, tag `v0.1.0`, then the awesome-blood lists.

Out of scope: making decisions from the probabilities, and any other model provider.
