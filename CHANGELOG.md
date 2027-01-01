# Changelog

## 0.2.0, 2027-01-01

- For Blood 0.0.30. The library is the same, but your program now has to provide a `tls.Tls` layer, such as `tls.Unaudited`, next to its `http` layer. It needs `tls` in `deps` for that, and no longer in `grants`.

## 0.1.0, 2026-12-26

The first version, for Blood 0.0.23.

- A struct is the set of questions: `Yes`, `Choice<E>` and `Score<L>`. What the API would refuse, the compiler refuses.
- `ask`, and `ask_all` for many states at once.
- Every answer is checked: it has to be there, among the options and in its range.
- `models`, `long_context`, and `headers` for a gateway.
- Retries within 30 s, as TypeSafe's own clients do.
- `Record` and `Replay` keep answers in files, in the format of the Rust client.
- `Form`, `ask_form` and `ask_form_all` for questions that are known only at run time.
- Experimental: images, and `Region` for where something is in one.

Tried with the real API: `just models`, `just example` and `just battery`, once each. Not tried there: images, forms, and many questions at once.
