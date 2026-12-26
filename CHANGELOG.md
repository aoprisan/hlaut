# Changelog

## 0.1.0, not released yet

The first version, for Blood 0.0.22.

- A struct is the set of questions: `Yes`, `Choice<E>` and `Score<L>`. What the API would refuse, the compiler refuses.
- `ask`, and `ask_all` for many states at once.
- Retries within 30 s, as TypeSafe's own clients do.
- `Record` and `Replay` keep answers in files, in the format of the Rust client.
- `Form` for questions that are known only at run time.
- Experimental: images, and `Region` for where something is in one.

Not tried with the real API yet.
