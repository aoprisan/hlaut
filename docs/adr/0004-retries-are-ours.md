# 4. Retries are ours, and a call has a budget

**Status:** accepted.

**Context.** `docs/wire.md` section 10 lists what TypeSafe's own clients do. `http.execute_with_retry` can't follow it: its list of statuses is fixed and lacks 529, it doesn't know `retry-after-ms`, and it can't count the tries in a header.

**Decision.**

- Our own loop in `client.blood`. `Retry.wait` does the arithmetic: error, retries so far, time spent and a random byte in, wait or "give up" out. It has no clock and no random source, so it is tested with plain values, and the loop with `std.sys.Clock.Test`.
- The budget of 30 s is for the whole call. The reference clients only skip a wait that would reach it; we also cut the last try short, so that a call is over when it says.
- A last try with less than a second for its answer isn't made. The error before it says more than "timed out".
- If the server asks for a longer wait than there is budget, the error is reported at once, with the wait in `wait`.
- `retry-after` as a date is compared with the `date` of the same answer. Our own clock can be wrong.
- What can't come out differently isn't retried: a bad URL is `Setup`, an answer we can't read is `Unexpected`, and `Cancelled` is new.

**Consequences.**

- `ask` now also `needs { std.sys.Clock, std.sys.Random }`. `std.sys.Host` has both.
- A try that timed out may still have been answered, and billed. We retry it anyway, as the reference clients do; asking twice changes nothing else.
- With a `timeout` above 30 s, `retry.budget` has to go up too.
