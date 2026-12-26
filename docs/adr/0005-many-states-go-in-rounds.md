# 5. Many states go in rounds

**Status:** accepted.

**Context.** `http.Client.execute_all` sends many requests at once and gives the results in order. It doesn't retry a POST. It counts `total_ms` and `connect_ms` from the start of the batch, so with our 10 s everything still in the queue after 10 s would fail.

**Decision.**

- `Jev.ask_all` sends every state once, waits once, and sends those that failed again. After a "too many requests" it helps nobody if the others go on at full speed.
- `connect_ms` and `total_ms` grow with the length of the queue. `headers_ms` and `idle_ms` stay at `timeout_ms`, which is what ends a try that hangs.
- `retry.budget_ms` limits only a wait. A limit for the whole would depend on the number of states.
- `at_once` has no default, since only the caller knows their rate limit. It ends at 64, where `http` stops opening connections to one host.
- One `Result` per state. The function itself doesn't fail.

**Consequences.**

- One slow or failing state holds up the end, but not the other answers of the same round.
- Everything is in memory until the end.
- Measured on 2026-12-26 with `tools/fake_jev.py` on the same machine, 0.1 s for each answer: 1000 states, 16 at once, took 7.0 s. The best possible is 6.3 s, and one after the other takes at least 100 s.
